import 'package:any/any.dart';
import 'package:example/model/application_state.dart';

class OnTaskInput extends Msg {
  const OnTaskInput({this.title, this.description});

  final String? title;
  final String? description;

  @override
  void update(ModelRef f) {
    f.update<ApplicationState>(
      (state) => state.copyWith(
        title: title,
        description: description,
      ),
    );
  }
}