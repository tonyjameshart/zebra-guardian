/// Zara text-to-speech (Tony, 2026-12-17): Ask Zara answers can be
/// read aloud with the phone's built-in voice. No account, no
/// credits, no diagnosis/dosing. If the device has no voice for
/// the app language, speak() returns false and the caller says so
/// honestly; the text answer always stays on screen.
library;

import 'package:flutter_tts/flutter_tts.dart';

abstract class ZaraTtsService {
  /// Speaks [text] in English or Spanish. Completes when speech
  /// finishes or is stopped. False = voice unavailable.
  Future<bool> speak(String text, {required bool spanish});
  Future<void> stop();
}

final ZaraTtsService sharedZaraTts = PluginZaraTtsService();

class PluginZaraTtsService implements ZaraTtsService {
  PluginZaraTtsService([FlutterTts? plugin]) : _tts = plugin ?? FlutterTts();
  final FlutterTts _tts;
  bool _configured = false;

  @override
  Future<bool> speak(String text, {required bool spanish}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;
    try {
      if (!_configured) {
        await _tts.awaitSpeakCompletion(true);
        _configured = true;
      }
      final language = spanish ? 'es-ES' : 'en-US';
      final available = await _tts.isLanguageAvailable(language);
      if (available != true) return false;
      await _tts.setLanguage(language);
      await _tts.setSpeechRate(0.5);
      final result = await _tts.speak(trimmed);
      return result == 1;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {
      // Stopping a silent engine is not an error worth surfacing.
    }
  }
}
