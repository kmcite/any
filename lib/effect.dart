part of 'any.dart';

/// Sends [msg] once after the first frame, when [BuildContext] is available.
///
/// Does not subscribe to the model; [child] is passed through unchanged.
class AnyRunOnce extends StatefulWidget {
  const AnyRunOnce({
    super.key,
    required this.msg,
    this.child = const SizedBox.shrink(),
  });

  final Msg msg;
  final Widget child;

  @override
  State<AnyRunOnce> createState() => _AnyRunOnceState();
}

class _AnyRunOnceState extends State<AnyRunOnce> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _dispatch());
  }

  Future<void> _dispatch() async {
    if (!mounted) return;
    await context.dispatch(widget.msg);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Like [AnyRunOnce], but re-sends when [msg] changes (for example route args).
class AnyMsgEffect extends StatefulWidget {
  const AnyMsgEffect({
    super.key,
    required this.msg,
    this.child = const SizedBox.shrink(),
  });

  final Msg msg;
  final Widget child;

  @override
  State<AnyMsgEffect> createState() => _AnyMsgEffectState();
}

class _AnyMsgEffectState extends State<AnyMsgEffect> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _dispatch());
  }

  @override
  void didUpdateWidget(covariant AnyMsgEffect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.msg != widget.msg) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _dispatch());
    }
  }

  Future<void> _dispatch() async {
    if (!mounted) return;
    await context.dispatch(widget.msg);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}