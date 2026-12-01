import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/task_failure.dart';
import '../domain/task.dart';
import 'tasks_view_model.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final int? taskId;

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'Alta':
        return Colors.red.shade700;
      case 'Media':
        return Colors.amber.shade800;
      default:
        return Colors.blueGrey;
    }
  }

  Future<void> _editTitle(BuildContext context, Task task) async {
    final newTitle = await showDialog<String>(
      context: context,
      builder: (dialogContext) => _EditTitleDialog(initialTitle: task.title),
    );

    if (!context.mounted || newTitle == null || newTitle.length < 3) return;
    try {
      await context.read<TasksViewModel>().updateTask(
        task.copyWith(title: newTitle),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Tarea actualizada')));
      }
    } on TaskFailure catch (failure) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure.message)));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('No se pudo actualizar')));
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar tarea'),
        content: Text('¿Eliminar "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await context.read<TasksViewModel>().deleteTask(task.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Tarea eliminada')));
        context.pop();
      }
    } on TaskFailure catch (failure) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure.message)));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo eliminar la tarea')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();
    final task = viewModel.findTask(taskId);

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de tarea'), centerTitle: true),
      body: task == null
          ? const Center(child: Text('No se encontró esta tarea.'))
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: task.isCompleted
                        ? Colors.green.withAlpha(25)
                        : Colors.amber.withAlpha(25),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: task.isCompleted
                          ? Colors.green
                          : Colors.amber.shade800,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        task.isCompleted ? Icons.check_circle : Icons.pending,
                        color: task.isCompleted
                            ? Colors.green
                            : Colors.amber.shade800,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        task.isCompleted
                            ? 'Tarea Finalizada'
                            : 'Tarea en Progreso',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: task.isCompleted
                              ? Colors.green.shade900
                              : Colors.amber.shade900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  task.title,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Text(
                  task.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      avatar: const Icon(Icons.flag, size: 16),
                      label: Text('Prioridad: ${task.priority}'),
                      backgroundColor: _getPriorityColor(task.priority)
                          .withAlpha(25),
                    ),
                    Chip(
                      avatar: const Icon(Icons.person, size: 16),
                      label: Text('Usuario #${task.userId}'),
                    ),
                    Chip(label: Text('ID #${task.id}')),
                  ],
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  onPressed: viewModel.isSaving
                      ? null
                      : () {
                          context.read<TasksViewModel>().toggleCompleted(
                            task.id,
                          );
                        },
                  icon: Icon(task.isCompleted ? Icons.undo : Icons.check),
                  label: Text(
                    task.isCompleted
                        ? 'Marcar como pendiente'
                        : 'Marcar como completada',
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: viewModel.isSaving
                      ? null
                      : () => _editTitle(context, task),
                  icon: const Icon(Icons.edit),
                  label: Text(
                    viewModel.isSaving ? 'Guardando...' : 'Editar título',
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade700,
                  ),
                  onPressed: viewModel.isSaving
                      ? null
                      : () => _confirmDelete(context, task),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Eliminar tarea'),
                ),
              ],
            ),
    );
  }
}

class _EditTitleDialog extends StatefulWidget {
  const _EditTitleDialog({required this.initialTitle});

  final String initialTitle;

  @override
  State<_EditTitleDialog> createState() => _EditTitleDialogState();
}

class _EditTitleDialogState extends State<_EditTitleDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialTitle);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar título'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(
          labelText: 'Título',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
