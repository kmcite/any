import 'package:any/any.dart';
import 'package:example/model/application_state.dart';
import 'package:example/model/theme_preference.dart';
import 'package:example/msg/on_theme_tick.dart';
import 'package:example/repositories/tasks.dart';
import 'package:example/view/tasks_app.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(
    AnyScope(
      repositories: [
        Binding(TasksRepository()),
      ],
      init: (Init f) => [
        ThemeMode.system,
        ThemePreference(),
        f.getRepository<TasksRepository>().increment(0),
        const ApplicationState(),
      ],
      bootstrap: [
        Msg.function(
          (f) => f.update<int>((s) => 10000),
          debugLabel: 'seed counter',
        ),
      ],
      subscriptions: (Init f) => [
        Subscription.msgs(
          () => themeTickStream(),
          debugLabel: 'theme.tick',
        ),
      ],
      child: const TasksApp(),
    ),
  );
}
