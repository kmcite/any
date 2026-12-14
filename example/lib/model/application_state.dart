import 'package:example/models/task.dart';

/// Slice of the app model: task list and draft fields.
class ApplicationState {
  const ApplicationState({
    this.title = '',
    this.description = '',
    this.tasks = const [],
  });

  final String title;
  final String description;
  final List<Task> tasks;

  ApplicationState copyWith({
    String? title,
    String? description,
    List<Task>? tasks,
  }) {
    return ApplicationState(
      title: title ?? this.title,
      description: description ?? this.description,
      tasks: tasks ?? this.tasks,
    );
  }
}