import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../app_keys.dart';
import 'ads_support.dart';

/// Called wherever an ad failed to show or load. The app never waits on or
/// breaks because of an ad - this only tells the user *why* none appeared
/// when the reason is a real lack of internet. A failure while online
/// (no fill, SDK hiccup) stays silent.
///
/// Throttled so a banner failing on every screen doesn't spam snackbars.
class OfflineNotice {
  OfflineNotice._();

  static const Duration _minGap = Duration(minutes: 2);
  static DateTime? _lastShown;
  static bool _checking = false;

  static Future<void> notifyIfOffline() async {
    if (!adsSupported || _checking) return;
    final DateTime? last = _lastShown;
    if (last != null && DateTime.now().difference(last) < _minGap) return;
    _checking = true;
    try {
      if (await _hasInternet()) return;
      final BuildContext? context = rootNavigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      final String text = AppLocalizations.of(context).adsNoInternet;
      _lastShown = DateTime.now();
      appMessengerKey.currentState
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.wifi_off_rounded, size: 18),
                const SizedBox(width: 10),
                Expanded(child: Text(text)),
              ],
            ),
          ),
        );
    } catch (_) {
      // A notice is never worth an exception.
    } finally {
      _checking = false;
    }
  }

  static Future<bool> _hasInternet() async {
    try {
      final List<InternetAddress> r = await InternetAddress.lookup(
        'google.com',
      ).timeout(const Duration(seconds: 3));
      return r.isNotEmpty && r.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
