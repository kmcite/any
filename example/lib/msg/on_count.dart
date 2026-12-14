import 'package:any/any.dart';
import 'package:example/repositories/tasks.dart';

class OnCount extends Msg {
  const OnCount();

  @override
  void update(ModelRef f) {
    f.update<int>(
      (count) => f.getRepository<TasksRepository>().increment(count),
    );
  }
}