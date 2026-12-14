/// Elm-shaped state for Flutter: **init** model in [AnyScope], change it only via
/// [Msg.update] on [ModelRef], observe with [AnyScopeBuildContext.watch], and
/// wire outside streams with [Subscription] + [AnyScope.subscriptions].
library;

import 'dart:async'
    show FutureOr, StreamSubscription, scheduleMicrotask, unawaited;
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/widgets.dart';

part 'binding.dart';
part 'msg.dart';
part 'scope.dart';
part 'any_scope.dart';
part 'selector.dart';
part 'context.dart';
part 'logging.dart';
part 'effect.dart';
part 'subscription.dart';