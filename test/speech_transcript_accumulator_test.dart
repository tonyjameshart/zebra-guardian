import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/voice/speech_service.dart';

void main() {
  group('SpeechTranscriptAccumulator never loses words', () {
    test('cumulative partials extend: pain -> pain in -> pain in knee', () {
      final acc = SpeechTranscriptAccumulator();
      expect(acc.add('pain'), 'pain');
      expect(acc.add('pain in'), 'pain in');
      expect(acc.add('pain in knee'), 'pain in knee');
    });

    test('non-cumulative last-word partials accumulate, not overwrite', () {
      // Tony bug 2026-12-17: only the last word was logged. Some
      // recognizers emit only the newest word per partial.
      final acc = SpeechTranscriptAccumulator();
      expect(acc.add('pain'), 'pain');
      expect(acc.add('in'), 'pain in');
      expect(acc.add('knee'), 'pain in knee');
    });

    test('shrinking partial does not drop earlier words', () {
      final acc = SpeechTranscriptAccumulator();
      acc.add('pain in knee');
      expect(acc.add('knee'), 'pain in knee');
      expect(acc.add('pain in'), 'pain in knee');
    });

    test('duplicate partials dedupe without dropping', () {
      final acc = SpeechTranscriptAccumulator();
      acc.add('pain in');
      expect(acc.add('pain in'), 'pain in');
      expect(acc.add('pain in knee'), 'pain in knee');
      expect(acc.add('pain in knee'), 'pain in knee');
    });

    test('restart final segments append after banked segment', () {
      final acc = SpeechTranscriptAccumulator();
      expect(acc.add('pain in', isFinal: true), 'pain in');
      expect(acc.add('knee'), 'pain in knee');
      expect(acc.add('knee hurts', isFinal: true), 'pain in knee hurts');
    });

    test('restart overlap dedupes the shared word', () {
      final acc = SpeechTranscriptAccumulator();
      acc.add('pain in knee', isFinal: true);
      expect(acc.add('knee hurts today'), 'pain in knee hurts today');
    });

    test('unfinalized segment banks on restart instead of vanishing', () {
      final acc = SpeechTranscriptAccumulator();
      acc.add('dolor en');
      expect(acc.bankSegment(), 'dolor en');
      expect(acc.add('la rodilla'), 'dolor en la rodilla');
    });

    test('hypothesis correction replaces tail, keeps prefix', () {
      final acc = SpeechTranscriptAccumulator();
      acc.add('pain in nee');
      expect(acc.add('pain in knee'), 'pain in knee');
    });

    test('spanish cumulative and restart segments', () {
      final acc = SpeechTranscriptAccumulator();
      acc.add('me duele');
      acc.add('me duele la', isFinal: true);
      expect(acc.add('rodilla mucho'), 'me duele la rodilla mucho');
    });

    test('empty results never clear the transcript', () {
      final acc = SpeechTranscriptAccumulator();
      acc.add('pain in knee');
      expect(acc.add(''), 'pain in knee');
      expect(acc.add('   ', isFinal: true), 'pain in knee');
    });
    // Grok v39 cross-check repros (2026-12-17).
    test('H1 cumulative revision of a middle word does not duplicate', () {
      final acc = SpeechTranscriptAccumulator();
      expect(acc.add('take two pills'), 'take two pills');
      expect(acc.add('take 2 pills'), 'take 2 pills');
      expect(acc.add('take 2 pills now'), 'take 2 pills now');
    });

    test('H1 cumulative revision of first word after prefix growth', () {
      final acc = SpeechTranscriptAccumulator();
      acc.add('their');
      acc.add('their knee');
      expect(acc.add('there knee hurts'), 'there knee hurts');
    });

    test('H2 repeated words survive on word-only recognizer', () {
      final acc = SpeechTranscriptAccumulator();
      expect(acc.add('no'), 'no');
      expect(acc.add('no'), 'no no');
      final acc2 = SpeechTranscriptAccumulator();
      acc2.add('very');
      acc2.add('very');
      expect(acc2.add('painful'), 'very very painful');
      final acc3 = SpeechTranscriptAccumulator();
      acc3.add('I');
      acc3.add('think');
      acc3.add('I');
      expect(acc3.add('can'), 'I think I can');
    });

    test('H2 repeated words survive cumulative recognizer', () {
      final acc = SpeechTranscriptAccumulator();
      acc.add('very');
      acc.add('very very');
      expect(acc.add('very very painful'), 'very very painful');
    });

    test('emoji and non-Latin words do not normalize together', () {
      final acc = SpeechTranscriptAccumulator();
      acc.add('😀');
      expect(acc.add('😢'), '😀 😢');
      final acc2 = SpeechTranscriptAccumulator();
      acc2.add('膝盖');
      expect(acc2.add('膝盖疼'), '膝盖疼');
    });

    test('mode relearns after banked segment', () {
      final acc = SpeechTranscriptAccumulator();
      acc.add('take two pills', isFinal: true);
      acc.add('no');
      expect(acc.add('no'), 'take two pills no no');
    });
  });
}
