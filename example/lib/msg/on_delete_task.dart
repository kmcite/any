import 'package:any/any.dart';
import 'package:example/model/application_state.dart';
import 'package:example/models/task.dart';
import 'package:example/repositories/tasks.dart';

class OnDeleteTask extends Msg {
  const OnDeleteTask(this.task);

  final Task task;

  @override
  void update(ModelRef f) {
    f.getRepository<TasksRepository>().remove(task);
    f.update<ApplicationState>(
      (state) => state.copyWith(
        tasks: state.tasks.where((item) => item.id != task.id).toList(),
      ),
    );
  }
}