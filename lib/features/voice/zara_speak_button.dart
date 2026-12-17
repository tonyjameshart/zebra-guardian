/// "Read answer aloud" button for Ask Zara (bubble sheet and
/// companion page): same button, same place, Android and iOS.
/// Tap to hear Zara's answer in the app language, tap again to
/// stop. Unavailable device voice is announced honestly and the
/// text answer remains.
library;

import 'package:flutter/material.dart';

import 'tts_service.dart';

class ZaraSpeakButton extends StatefulWidget {
  const ZaraSpeakButton({
    super.key,
    required this.text,
    required this.spanish,
    this.service,
  });

  final String text;
  final bool spanish;

  /// Test hook; defaults to the shared plugin-backed service.
  final ZaraTtsService? service;

  @override
  State<ZaraSpeakButton> createState() => _ZaraSpeakButtonState();
}

class _ZaraSpeakButtonState extends State<ZaraSpeakButton> {
  bool _speaking = false;
  int _seq = 0;

  ZaraTtsService get _service => widget.service ?? sharedZaraTts;
  String get _label => _speaking
      ? (widget.spanish ? 'Detener lectura' : 'Stop reading')
      : (widget.spanish ? 'Leer respuesta en voz alta' : 'Read answer aloud');

  @override
  void dispose() {
    if (_speaking) _service.stop().ignore();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_speaking) {
      _seq++;
      await _service.stop();
      if (mounted) setState(() => _speaking = false);
      return;
    }
    final seq = ++_seq;
    setState(() => _speaking = true);
    final ok = await _service.speak(widget.text, spanish: widget.spanish);
    if (!mounted || seq != _seq) return;
    setState(() => _speaking = false);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.spanish
                ? 'La voz del teléfono no está disponible ahora. '
                      'La respuesta sigue en pantalla.'
                : 'Phone voice is not available right now. '
                      'The answer stays on screen.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: _label,
      child: OutlinedButton.icon(
        key: const ValueKey('zara-speak-button'),
        onPressed: _toggle,
        icon: Icon(
          _speaking ? Icons.stop_circle_outlined : Icons.volume_up_outlined,
        ),
        label: Text(_label),
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
      ),
    );
  }
}
