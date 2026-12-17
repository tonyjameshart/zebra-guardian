/// Hands-free "Zara ..." voice commands (Tony, 2026-12-17).
/// Recognized at the end of a dictation (or as a "Zara ask ..."
/// prefix), stripped from the transcript so commands never land
/// in a log, and acted on by the hosting page/field. English and
/// Spanish, accents optional because recognizers drop them.
library;

enum ZaraVoiceCommand { stop, save, cancel, read, ask }

class ZaraVoiceCommandMatch {
  const ZaraVoiceCommandMatch(this.command, this.cleanedText, {this.argument});
  final ZaraVoiceCommand command;

  /// Transcript with the command phrase removed. For [ask] this
  /// is the question itself.
  final String cleanedText;
  final String? argument;
}

const _save =
    r'(?:log it|log this|save it|save this|save|'
    r'reg[ií]stralo|registra eso|gu[aá]rdalo|guarda eso|guardar)';
const _stop = r'(?:stop|done|detente|para|termina|listo)';
const _cancel = r'(?:cancel|cancel that|cancela|cancelar|olv[ií]dalo)';
const _read =
    r'(?:read it|read that|read aloud|l[eé]elo|lee eso|'
    r'lee en voz alta)';

final _trailing = RegExp(
  r'^(.*?)[\s,;:.!?]*\b(?:hey\s+|oye\s+)?zara[\s,]+'
  '(?:($_save)|($_stop)|($_cancel)|($_read))'
  r'[\s.!?]*$',
  caseSensitive: false,
);
final _askPrefix = RegExp(
  r'^\s*(?:hey\s+|oye\s+)?zara[\s,]+(?:ask|pregunta(?:le)?)\s+(.+?)\s*$',
  caseSensitive: false,
);

/// Parse [transcript] for a Zara command. Returns null when the
/// words are plain dictation. "Zara ask X ... Zara stop" yields
/// ask with X, so full hands-free control works in one breath.
ZaraVoiceCommandMatch? parseZaraVoiceCommand(String transcript) {
  final text = transcript.trim();
  if (text.isEmpty) return null;
  final trailing = _trailing.firstMatch(text);
  if (trailing != null) {
    final before = (trailing.group(1) ?? '').trim();
    final command = trailing.group(2) != null
        ? ZaraVoiceCommand.save
        : trailing.group(3) != null
        ? ZaraVoiceCommand.stop
        : trailing.group(4) != null
        ? ZaraVoiceCommand.cancel
        : ZaraVoiceCommand.read;
    // "... Zara ask what changed, Zara stop": the stop ends an
    // ask, it does not replace it.
    final inner = parseZaraVoiceCommand(before);
    if (inner != null && inner.command == ZaraVoiceCommand.ask) {
      return inner;
    }
    return ZaraVoiceCommandMatch(command, before);
  }
  final ask = _askPrefix.firstMatch(text);
  if (ask != null) {
    var question = ask.group(1)!.trim();
    // A trailing command inside the question still applies.
    final inner = parseZaraVoiceCommand(question);
    if (inner != null && inner.command != ZaraVoiceCommand.ask) {
      question = inner.cleanedText;
      if (inner.command == ZaraVoiceCommand.save ||
          inner.command == ZaraVoiceCommand.read) {
        return ZaraVoiceCommandMatch(
          inner.command,
          question,
          argument: question,
        );
      }
    }
    return ZaraVoiceCommandMatch(
      ZaraVoiceCommand.ask,
      question,
      argument: question,
    );
  }
  return null;
}
