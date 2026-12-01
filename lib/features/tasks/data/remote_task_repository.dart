import 'package:dio/dio.dart';

import '../../../core/task_failure.dart';
import '../domain/task.dart';
import 'task_api_service.dart';
import 'task_repository.dart';

class RemoteTaskRepository implements TaskRepository {
  RemoteTaskRepository(this._apiService);

  final TaskApiService _apiService;
  List<Task> _tasks = [];

  Never _mapError(Object error) {
    if (error is DioException) {
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        throw const TaskFailure('El servidor tardó demasiado.');
      }
      if (error.response?.statusCode != null) {
        throw TaskFailure(
          'La API respondió con HTTP ${error.response!.statusCode}.',
        );
      }
      throw const TaskFailure('Revisa tu conexión a internet.');
    }
    if (error is FormatException) {
      throw const TaskFailure('La API devolvió datos inesperados.');
    }
    throw error;
  }

  @override
  Future<List<Task>> getTasks() async {
    try {
      _tasks = await _apiService.getTasks();
      return List.unmodifiable(_tasks);
    } catch (error) {
      _mapError(error);
    }
  }

  @override
  void save(Task task) {
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index == -1) return;
    _tasks[index] = task;
  }

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async {
    try {
      final response = await _apiService.createTask(title);
      final task = Task(
        id: response.id,
        title: title,
        description: description,
        priority: priority,
        isCompleted: false,
        userId: response.userId,
      );
      _tasks = [..._tasks, task];
      return task;
    } catch (error) {
      _mapError(error);
    }
  }

  @override
  Future<void> updateTask(Task task) async {
    try {
      await _apiService.updateTask(task);
      save(task);
    } catch (error) {
      _mapError(error);
    }
  }

  @override
  Future<void> deleteTask(int id) async {
    try {
      await _apiService.deleteTask(id);
      _tasks = _tasks.where((task) => task.id != id).toList();
    } catch (error) {
      _mapError(error);
    }
  }
}
