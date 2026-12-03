import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/features/tasks/presentation/task_form_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  testWidgets('formulario pide un título obligatorio', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TaskFormScreen()));
    await tester.tap(find.text('Guardar borrador'));
    await tester.pump();

    expect(
      find.text('El título es obligatorio para registrar la tarea.'),
      findsOneWidget,
    );
  });

  testWidgets('lista muestra estado vacío y error sin red', (tester) async {
    final emptyModel = TasksViewModel(FakeTaskRepository([]));
    await emptyModel.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: emptyModel,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );
    expect(
      find.text('No hay tareas asignadas a este usuario.'),
      findsOneWidget,
    );

    final errorModel = TasksViewModel(FakeTaskRepository([], shouldFail: true));
    await errorModel.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: errorModel,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );
    expect(find.text('Revisa tu conexión a internet.'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });
}
