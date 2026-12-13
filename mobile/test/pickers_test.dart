import 'package:flutter_test/flutter_test.dart';
import 'package:todo/proto/item.pb.dart';
import 'package:todo/widgets/effort_picker.dart';
import 'package:todo/widgets/label_picker.dart';

void main() {
  group('EffortPickerResult', () {
    test('selected carries the name', () {
      final result = EffortPickerResult.selected('high');

      expect(result.name, equals('high'));
      expect(result.hasSelection, isTrue);
      expect(result.aborted, isFalse);
      expect(result.dismissed, isFalse);
    });

    test('selecting No effort is still a selection', () {
      expect(EffortPickerResult.selected('').hasSelection, isTrue);
    });

    test('aborted carries the error', () {
      final result = EffortPickerResult.aborted('boom');

      expect(result.error, equals('boom'));
      expect(result.aborted, isTrue);
      expect(result.hasSelection, isFalse);
      expect(result.dismissed, isFalse);
    });

    test('dismissed has no selection', () {
      final result = EffortPickerResult.dismissed();

      expect(result.dismissed, isTrue);
      expect(result.hasSelection, isFalse);
      expect(result.aborted, isFalse);
    });
  });

  group('LabelPickerResult', () {
    test('selected carries the label', () {
      final label = Label(id: 1, name: 'home');
      final result = LabelPickerResult.selected(label);

      expect(result.label, same(label));
      expect(result.hasSelection, isTrue);
      expect(result.aborted, isFalse);
    });

    test('selected without a label means dismissed', () {
      final result = LabelPickerResult.selected(null);

      expect(result.hasSelection, isFalse);
      expect(result.aborted, isFalse);
    });

    test('aborted carries the error', () {
      final result = LabelPickerResult.aborted('boom');

      expect(result.error, equals('boom'));
      expect(result.aborted, isTrue);
      expect(result.hasSelection, isFalse);
    });
  });
}
