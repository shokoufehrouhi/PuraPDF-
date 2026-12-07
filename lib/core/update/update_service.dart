import 'package:flutter/foundation.dart';
import 'package:in_app_update/in_app_update.dart';

/// Android-only: Google Play's own in-app update dialog. Only works for
/// builds installed from Play, and only when a higher versionCode is live.
bool get updatePromptSupported =>
    defaultTargetPlatform == TargetPlatform.android;

/// Offers a Play "flexible" update at app start: a native dialog with
/// Update / No thanks. "No thanks" just continues into the app; "Update"
/// downloads in the background and Play installs it when the app next
/// goes to the background or restarts.
///
/// Ads must never appear on top of (or while waiting behind) that dialog:
/// [dialogOpen] is true from the moment the prompt is requested until the
/// user has answered it, and every ad entry point checks it — the app-open
/// ad in `main.dart` simply waits for [checkAndPrompt] to return, so it
/// shows right after the dialog closes.
class UpdateService {
  UpdateService._();

  static final UpdateService instance = UpdateService._();

  final ValueNotifier<bool> _dialogOpen = ValueNotifier<bool>(false);

  /// True while the update dialog may be on screen.
  bool get dialogOpen => _dialogOpen.value;

  /// Completes once the user has answered the dialog, or immediately when
  /// there's no update / this isn't a Play install / anything goes wrong —
  /// an update prompt is never worth blocking or crashing the app.
  Future<void> checkAndPrompt() async {
    if (!updatePromptSupported) return;
    try {
      final AppUpdateInfo info = await InAppUpdate.checkForUpdate().timeout(
        const Duration(seconds: 5),
      );
      if (info.updateAvailability != UpdateAvailability.updateAvailable ||
          !info.flexibleUpdateAllowed) {
        return;
      }
      _dialogOpen.value = true;
      // Resolves when the user taps Update or No thanks (the native dialog
      // is modal); a denied update returns normally, so we just carry on.
      await InAppUpdate.startFlexibleUpdate();
    } catch (_) {
      // Not installed from Play, no network, user cancelled, ... all fine.
    } finally {
      _dialogOpen.value = false;
    }
  }
}
