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
  });
}
