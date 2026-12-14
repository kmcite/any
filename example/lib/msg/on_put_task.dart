import 'package:any/any.dart';
import 'package:example/model/application_state.dart';
import 'package:example/models/task.dart';
import 'package:example/repositories/tasks.dart';

class OnPutTask extends Msg {
  const OnPutTask();

  @override
  Future<void> update(ModelRef f) async {
    final draft = f.read<ApplicationState>();
    final title = draft.title.trim();
    if (title.isEmpty) return;

    final task = Task(
      id: DateTime.now().toIso8601String(),
      title: title,
      description: draft.description.trim(),
    );

    await f.getRepository<TasksRepository>().put(task);
    f.update<ApplicationState>(
      (state) => state.copyWith(
        title: '',
        description: '',
        tasks: [...state.tasks, task],
      ),
    );
  }
}