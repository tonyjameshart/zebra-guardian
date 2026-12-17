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
import 'tts_service.dart';
import 'zara_voice_command.dart';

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
    this.onVoiceCommand,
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

  /// Host handling for "Zara ..." commands (save/read/ask).
  /// Return true when handled; stop/cancel always work here.
  final bool Function(ZaraVoiceCommand command, String cleanedText)?
  onVoiceCommand;

  @override
  State<VoiceTextField> createState() => _VoiceTextFieldState();
}

class _VoiceTextFieldState extends State<VoiceTextField> {
  bool _listening = false;
  bool _commandFired = false;
  String? _pendingAsk;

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
    _commandFired = false;
    _pendingAsk = null;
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
    final match = parseZaraVoiceCommand(words);
    final cleaned = match?.cleanedText ?? words;
    final prefix = _prefix.trimRight();
    final text = cleaned.isEmpty
        ? _prefix
        : (prefix.isEmpty ? cleaned : '$prefix $cleaned');
    widget.controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    widget.onChanged?.call(text);
    if (match == null || _commandFired) return;
    if (match.command == ZaraVoiceCommand.ask) {
      // Wait for Stop (button or "Zara stop") so the whole
      // question is heard before Zara answers.
      _pendingAsk = match.cleanedText;
      return;
    }
    _commandFired = true;
    _runCommand(match.command, text);
  }

  Future<void> _runCommand(ZaraVoiceCommand command, String text) async {
    final spanish = context.appLanguage == AppLanguage.spanish;
    await _service.stop();
    if (!mounted) return;
    switch (command) {
      case ZaraVoiceCommand.stop:
        break;
      case ZaraVoiceCommand.save:
        if (widget.onVoiceCommand?.call(command, text) != true) {
          if (widget.onSubmitted != null) {
            widget.onSubmitted!(text);
          } else {
            _snack(
              spanish
                  ? 'Dictado detenido. Toca Guardar en esta página.'
                  : 'Dictation stopped. Tap Save on this page.',
            );
          }
        }
      case ZaraVoiceCommand.read:
        if (widget.onVoiceCommand?.call(command, text) != true) {
          final ok = await sharedZaraTts.speak(text, spanish: spanish);
          if (!ok && mounted) {
            _snack(
              spanish
                  ? 'No hay voz disponible para leer en este teléfono.'
                  : 'No voice is available to read aloud on this phone.',
            );
          }
        }
      case ZaraVoiceCommand.cancel:
        if (widget.onVoiceCommand?.call(command, text) == true) break;
        final discard = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(spanish ? '¿Descartar dictado?' : 'Discard dictation?'),
            content: Text(
              spanish
                  ? 'Se quitará lo dictado en esta sesión. Lo que ya '
                        'estaba escrito se queda.'
                  : 'What you dictated in this session will be removed. '
                        'Text that was already there stays.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(spanish ? 'Seguir editando' : 'Keep editing'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(spanish ? 'Descartar' : 'Discard'),
              ),
            ],
          ),
        );
        if (discard == true && mounted) {
          widget.controller.value = TextEditingValue(
            text: _prefix,
            selection: TextSelection.collapsed(offset: _prefix.length),
          );
          widget.onChanged?.call(_prefix);
        }
      case ZaraVoiceCommand.ask:
        break;
    }
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _sessionEnded() {
    _ownsSession = false;
    if (mounted) setState(() => _listening = false);
    final ask = _pendingAsk;
    _pendingAsk = null;
    if (ask != null && ask.trim().isNotEmpty && mounted) {
      if (widget.onVoiceCommand?.call(ZaraVoiceCommand.ask, ask) != true) {
        widget.onSubmitted?.call(ask);
      }
    }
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
    final spanish = context.appLanguage == AppLanguage.spanish;
    final field = TextField(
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
          icon: Icon(_listening ? Icons.stop_circle : Icons.mic_none_outlined),
          color: _listening ? tokens.terracotta : null,
          tooltip: _listening
              ? (spanish ? 'Detener dictado' : 'Stop dictation')
              : (spanish ? 'Dictar' : 'Dictate'),
          onPressed: _toggleDictation,
        ),
      ),
    );
    if (!_listening) return field;
    // While listening a big, labelled Stop button is always
    // visible under the field (Tony, 2026-12-17: the banner
    // said "tap Stop" but no Stop could be seen).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        field,
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Semantics(
                button: true,
                label: spanish ? 'Detener dictado' : 'Stop dictation',
                child: FilledButton.icon(
                  key: const ValueKey('voice-stop-button'),
                  onPressed: _toggleDictation,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 56),
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.errorContainer,
                    foregroundColor: Theme.of(
                      context,
                    ).colorScheme.onErrorContainer,
                  ),
                  icon: const Icon(Icons.stop, size: 28),
                  label: Text(
                    spanish ? 'Detener — escuchando…' : 'Stop — listening…',
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                spanish
                    ? 'O di «Zara detente», «Zara guárdalo»'
                    : 'Or say "Zara stop", "Zara log it"',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
