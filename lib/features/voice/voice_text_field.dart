/// A normal text field with a microphone button as its suffix
/// action: the one voice-input widget used everywhere in the app.
///
/// Tap the mic to dictate: partial results stream live into the
/// field's controller, appended after whatever text is already
/// there. Tap again (or pause) to stop. If recognition is
/// unavailable or permission is denied, the user gets one brief
/// message and the field keeps working as a plain keyboard field;
/// dictation never blocks typing.
library;

import 'package:flutter/material.dart';

import '../../l10n/app_language.dart';
import '../../theme.dart';
import 'speech_service.dart';

class VoiceTextField extends StatefulWidget {
  const VoiceTextField({
    super.key,
    required this.controller,
    this.labelText,
    this.hintText,
    this.keyboardType,
    this.onSubmitted,
    this.onChanged,
    this.prefixIcon,
    this.maxLines = 1,
    this.minLines,
    this.textInputAction,
    this.border,
    this.alignLabelWithHint = false,
    this.service,
  });

  final TextEditingController controller;
  final String? labelText;
  final String? hintText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final Widget? prefixIcon;
  final int maxLines;
  final int? minLines;
  final TextInputAction? textInputAction;
  final InputBorder? border;
  final bool alignLabelWithHint;

  /// Test hook: the speech service to use. Defaults to the shared
  /// plugin-backed service.
  final SpeechInputService? service;

  @override
  State<VoiceTextField> createState() => _VoiceTextFieldState();
}

class _VoiceTextFieldState extends State<VoiceTextField> {
  bool _listening = false;

  /// Whether this field owns the shared service's current session.
  /// Dispose only stops a session this field started.
  bool _ownsSession = false;

  /// The text the field held when dictation started. Partial results
  /// describe the current utterance only, so they are appended after
  /// this prefix instead of replacing what was already typed.
  String _prefix = '';

  SpeechInputService get _service => widget.service ?? sharedSpeechService;

  @override
  void dispose() {
    if (_ownsSession) {
      _service.stop().ignore();
    }
    super.dispose();
  }

  Future<void> _toggleDictation() async {
    if (_listening) {
      await _service.stop();
      return;
    }
    final service = _service;
    if (!await service.initialize()) {
      _showUnavailable();
      return;
    }
    _prefix = widget.controller.text;
    final started = await service.start(
      onResult: _applyResult,
      onSessionEnd: _sessionEnded,
      onSessionEndReason: _sessionEndReason,
      // Keep listening across pauses until Stop is tapped (5-minute
      // cap in the service), same as Quick Note, so no words are
      // lost to a recognizer pause (owner report, 2026-12-17).
      continuous: true,
    );
    if (!mounted) return;
    if (started) {
      setState(() {
        _listening = true;
        _ownsSession = true;
      });
    } else {
      _showUnavailable();
    }
  }

  void _applyResult(String words, bool isFinal) {
    if (!mounted) return;
    final prefix = _prefix.trimRight();
    final text = words.isEmpty
        ? _prefix
        : (prefix.isEmpty ? words : '$prefix $words');
    widget.controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    widget.onChanged?.call(text);
  }

  void _sessionEnded() {
    _ownsSession = false;
    if (mounted) setState(() => _listening = false);
  }

  /// Endings the user did not choose are announced (EN/ES), never
  /// silent: the 5-minute cap and the long-silence cutoff.
  void _sessionEndReason(SpeechSessionEndReason reason) {
    if (!mounted) return;
    final spanish = context.appLanguage == AppLanguage.spanish;
    final message = switch (reason) {
      SpeechSessionEndReason.timeLimit =>
        spanish
            ? 'Dictado detenido: límite de 5 minutos. Toca el micrófono para seguir.'
            : 'Dictation stopped: 5-minute limit. Tap the mic to continue.',
      SpeechSessionEndReason.silenceTimeout =>
        spanish
            ? 'Dictado detenido tras una pausa larga. Toca el micrófono para seguir.'
            : 'Dictation stopped after a long pause. Tap the mic to continue.',
      _ => null,
    };
    if (message == null) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _showUnavailable() {
    if (!mounted) return;
    final spanish = context.appLanguage == AppLanguage.spanish;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          spanish
              ? 'La entrada por voz no está disponible ahora. '
                    'Escribir funciona como siempre.'
              : 'Voice input is not available right now. '
                    'Typing works as usual.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return TextField(
      controller: widget.controller,
      keyboardType: widget.keyboardType,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      textInputAction: widget.textInputAction,
      onSubmitted: widget.onSubmitted,
      onChanged: widget.onChanged,
      decoration: InputDecoration(
        labelText: widget.labelText,
        hintText: widget.hintText,
        alignLabelWithHint: widget.alignLabelWithHint,
        border: widget.border,
        prefixIcon: widget.prefixIcon,
        suffixIcon: IconButton(
          icon: Icon(_listening ? Icons.mic : Icons.mic_none_outlined),
          color: _listening ? tokens.terracotta : null,
          tooltip: _listening
              ? (context.appLanguage == AppLanguage.spanish
                    ? 'Detener dictado'
                    : 'Stop dictation')
              : (context.appLanguage == AppLanguage.spanish
                    ? 'Dictar'
                    : 'Dictate'),
          onPressed: _toggleDictation,
        ),
      ),
    );
  }
}
