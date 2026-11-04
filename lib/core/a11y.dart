/// Accessibility helpers shared by the low-effort surfaces.
///
/// Screen-reader announcements for things that otherwise only appear
/// briefly on screen (a saved log, a scan verdict). SnackBars are
/// easy to miss with TalkBack / VoiceOver; an explicit announcement
/// makes the outcome part of the spoken interface too.
library;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

/// Speaks [message] through the platform screen reader, without
/// moving focus. Both launch languages are left-to-right.
void announceForScreenReader(BuildContext context, String message) {
  SemanticsService.sendAnnouncement(
    View.of(context),
    message,
    TextDirection.ltr,
  );
}

/// True when the user has asked the system to reduce motion. The
/// shell uses it to drop the page-switch animation; surfaces with
/// their own animation should check it too.
bool prefersReducedMotion(BuildContext context) =>
    MediaQuery.maybeOf(context)?.disableAnimations ?? false;
