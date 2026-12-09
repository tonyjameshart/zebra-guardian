import 'package:flutter_test/flutter_test.dart';
import 'package:zebra_guardian/features/log/conversational_capture_parser.dart';

void main() {
  group('ConversationalCaptureParser', () {
    test('parses headache 7/10 and nausea after lunch', () {
      final result = ConversationalCaptureParser.parse('headache 7/10 and nausea after lunch');
      expect(result.symptoms.length, 2);
      expect(result.symptoms[0].name, 'headache');
      expect(result.symptoms[0].severity, 7);
      expect(result.symptoms[1].name, 'nausea');
      expect(result.symptoms[1].severity, null);
      expect(result.timeContext, 'after lunch');
      expect(result.meal, null);
      expect(result.needsReview, false);
    });

    test('parses severe headache and mild nausea', () {
      final result = ConversationalCaptureParser.parse('severe headache and mild nausea');
      expect(result.symptoms.length, 2);
      expect(result.symptoms[0].name, 'headache');
      expect(result.symptoms[0].severity, 9);
      expect(result.symptoms[1].name, 'nausea');
      expect(result.symptoms[1].severity, 3);
    });

    test('parses fatigue 4 out of 10 this morning', () {
      final result = ConversationalCaptureParser.parse('fatigue 4 out of 10 this morning');
      expect(result.symptoms.length, 1);
      expect(result.symptoms[0].name, 'fatigue');
      expect(result.symptoms[0].severity, 4);
      expect(result.timeContext, 'this morning');
    });

    test('parses mild fatigue', () {
      final result = ConversationalCaptureParser.parse('mild fatigue');
      expect(result.symptoms.length, 1);
      expect(result.symptoms[0].name, 'fatigue');
      expect(result.symptoms[0].severity, 3);
    });

    test('parses moderate joint pain', () {
      final result = ConversationalCaptureParser.parse('moderate joint pain');
      expect(result.symptoms.length, 1);
      expect(result.symptoms[0].name, 'joint_pain');
      expect(result.symptoms[0].severity, 6);
    });

    test('parses took my pill this morning', () {
      final result = ConversationalCaptureParser.parse('took my pill this morning');
      expect(result.medicationAction, 'took');
    });

    test('parses my dose was late', () {
      final result = ConversationalCaptureParser.parse('my dose was late');
      expect(result.medicationAction, 'late');
    });

    test('parses skipped my dose', () {
      final result = ConversationalCaptureParser.parse('skipped my dose');
      expect(result.medicationAction, 'skipped');
    });

    test('parses held my dose today', () {
      final result = ConversationalCaptureParser.parse('held my dose today');
      expect(result.medicationAction, 'held');
    });

    test('parses mi dosis fue tarde', () {
      final result = ConversationalCaptureParser.parse('mi dosis fue tarde');
      expect(result.medicationAction, 'late');
    });

    test('parses salté mi dosis', () {
      final result = ConversationalCaptureParser.parse('salté mi dosis');
      expect(result.medicationAction, 'skipped');
    });

    test('parses he suspendido mi dosis', () {
      final result = ConversationalCaptureParser.parse('he suspendido mi dosis');
      expect(result.medicationAction, 'held');
    });

    test('parses had eggs and toast for breakfast', () {
      final result = ConversationalCaptureParser.parse('had eggs and toast for breakfast');
      expect(result.meal, 'Breakfast');
      expect(result.foods.length, 2);
      expect(result.foods[0], 'eggs');
      expect(result.foods[1], 'toast');
    });

    test('parses logging breakfast: oatmeal and berries', () {
      final result = ConversationalCaptureParser.parse('logging breakfast: oatmeal and berries');
      expect(result.meal, 'Breakfast');
      expect(result.foods.length, 2);
      expect(result.foods[0], 'oatmeal');
      expect(result.foods[1], 'berries');
    });

    test('parses ate a banana for a snack', () {
      final result = ConversationalCaptureParser.parse('ate a banana for a snack');
      expect(result.meal, 'Snack');
      expect(result.foods.length, 1);
      expect(result.foods[0], 'banana');
    });

    test('parses desayuno: huevos y tostadas', () {
      final result = ConversationalCaptureParser.parse('desayuno: huevos y tostadas');
      expect(result.meal, 'Breakfast');
      expect(result.foods.length, 2);
      expect(result.foods[0], 'huevos');
      expect(result.foods[1], 'tostadas');
    });

    test('parses tuve dolor de cabeza y náuseas esta mañana', () {
      final result = ConversationalCaptureParser.parse('tuve dolor de cabeza y náuseas esta mañana');
      expect(result.symptoms.length, 2);
      expect(result.symptoms[0].name, 'headache');
      expect(result.symptoms[1].name, 'nausea');
      expect(result.timeContext, 'esta mañana');
      expect(result.needsReview, false);
    });

    test('parses dolor abdominal severo', () {
      final result = ConversationalCaptureParser.parse('dolor abdominal severo');
      expect(result.symptoms.length, 1);
      expect(result.symptoms[0].name, 'abdominal_pain');
      expect(result.symptoms[0].severity, 9);
    });

    test('parses miedo y fatiga', () {
      final result = ConversationalCaptureParser.parse('mareo y fatiga');
      expect(result.symptoms.length, 2);
      expect(result.symptoms[0].name, 'dizziness');
      expect(result.symptoms[1].name, 'fatigue');
    });

    test('parses the weather is nice today', () {
      final result = ConversationalCaptureParser.parse('the weather is nice today');
      expect(result.needsReview, true);
      expect(result.originalText, 'the weather is nice today');
      expect(result.symptoms.isEmpty, true);
    });

    test('parses something feels off but I cannot describe it', () {
      final result = ConversationalCaptureParser.parse('something feels off but I cannot describe it');
      expect(result.needsReview, true);
      expect(result.originalText, 'something feels off but I cannot describe it');
    });

    test('parses brain fog and fatigue', () {
      final result = ConversationalCaptureParser.parse('brain fog and fatigue');
      expect(result.symptoms.length, 2);
      expect(result.symptoms[0].name, 'brain_fog');
      expect(result.symptoms[1].name, 'fatigue');
      expect(result.symptoms[0].severity, null);
      expect(result.symptoms[1].severity, null);
    });

    test('parses hives after dinner', () {
      final result = ConversationalCaptureParser.parse('hives after dinner');
      expect(result.symptoms.length, 1);
      expect(result.symptoms[0].name, 'hives');
      expect(result.timeContext, 'after dinner');
      expect(result.meal, null);
    });

    test('parses nausea 8/10', () {
      final result = ConversationalCaptureParser.parse('nausea 8/10');
      expect(result.symptoms.length, 1);
      expect(result.symptoms[0].name, 'nausea');
      expect(result.symptoms[0].severity, 8);
    });

    test('parses moderate nausea and headache', () {
      final result = ConversationalCaptureParser.parse('moderate nausea and headache');
      expect(result.symptoms.length, 2);
      expect(result.symptoms[0].name, 'nausea');
      expect(result.symptoms[0].severity, 6);
      expect(result.symptoms[1].name, 'headache');
      expect(result.symptoms[1].severity, null);
    });

    test('parses had rice and beans for dinner', () {
      final result = ConversationalCaptureParser.parse('had rice and beans for dinner');
      expect(result.meal, 'Dinner');
      expect(result.foods.length, 2);
      expect(result.foods[0], 'rice');
      expect(result.foods[1], 'beans');
    });

    test('parses merienda: yogurt', () {
      final result = ConversationalCaptureParser.parse('merienda: yogurt');
      expect(result.meal, 'Snack');
      expect(result.foods.length, 1);
      expect(result.foods[0], 'yogurt');
    });

    test('parses fever and chills this evening', () {
      final result = ConversationalCaptureParser.parse('fever and chills this evening');
      expect(result.symptoms.length, 2);
      expect(result.symptoms[0].name, 'fever');
      expect(result.symptoms[1].name, 'chills');
      expect(result.timeContext, 'this evening');
    });

    test('parses empty string', () {
      final result = ConversationalCaptureParser.parse('');
      expect(result.needsReview, true);
    });

    test('parses constipation 3/10', () {
      final result = ConversationalCaptureParser.parse('constipation 3/10');
      expect(result.symptoms.length, 1);
      expect(result.symptoms[0].name, 'constipation');
      expect(result.symptoms[0].severity, 3);
    });
  });
}