import 'package:any/any.dart';
import 'package:example/model/theme_preference.dart';
import 'package:example/msg/on_count.dart';
import 'package:example/msg/on_toggle_dark.dart';
import 'package:example/view/custom_bar.dart';
import 'package:example/view/tasks_list.dart';
import 'package:material_ui/material_ui.dart';

/// Elm **view** root.
class TasksApp extends StatelessWidget {
  const TasksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: context.watch<ThemeMode>(),
      home: Scaffold(
        appBar: CustomBar(
          title: 'My Tasks',
          subtitle: 'Plan your day',
          firstIcon: context.watch<ThemePreference>().dark
              ? Icons.light_mode
              : Icons.dark_mode,
          onFirstCalled: () => context.send(const OnToggleDark()),
          secondIcon: Icons.bolt_rounded,
          hasUnreadNotifications: false,
          onSecondCalled: () => context.send(const OnCount()),
        ),
        body: const Padding(
          padding: EdgeInsets.all(16),
          child: TasksList(),
        ),
      ),
    );
  }
}
