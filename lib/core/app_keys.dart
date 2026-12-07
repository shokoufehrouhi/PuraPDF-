import 'package:flutter/material.dart';

/// Lets `_ShareIntentGate` push a route from a lifecycle callback, which
/// has no `BuildContext` of its own to work with.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

/// For snackbars raised from non-widget code (e.g. the ads layer).
final GlobalKey<ScaffoldMessengerState> appMessengerKey =
    GlobalKey<ScaffoldMessengerState>();
