import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_budy_exam/features/subjects/data/models/subject_model.dart';
import 'package:study_budy_exam/features/subjects/domain/entities/subject_palette.dart';

void main() {
  group('parseColor', () {
    test('maps every known legacy color name to its palette color', () {
      const expected = {
        'red': SubjectPalette.red,
        'orange': SubjectPalette.orange,
        'yellow': SubjectPalette.yellow,
        'green': SubjectPalette.green,
        'teal': SubjectPalette.teal,
        'blue': SubjectPalette.blue,
        'purple': SubjectPalette.purple,
        'pink': SubjectPalette.pink,
      };
      expected.forEach((name, color) {
        expect(SubjectModel.parseColor(name), color, reason: name);
      });
    });

    test('legacy names are matched ignoring case and spaces', () {
      expect(SubjectModel.parseColor(' Red '), SubjectPalette.red);
      expect(SubjectModel.parseColor('BLUE'), SubjectPalette.blue);
    });

    test('uses the fallback only for unknown values', () {
      expect(SubjectModel.parseColor('magenta'), SubjectPalette.fallback);
      expect(SubjectModel.parseColor(''), SubjectPalette.fallback);
      expect(SubjectModel.parseColor(null), SubjectPalette.fallback);
      expect(SubjectModel.parseColor(true), SubjectPalette.fallback);
    });

    test('keeps ARGB ints as they are', () {
      expect(SubjectModel.parseColor(SubjectPalette.teal), SubjectPalette.teal);
      expect(SubjectModel.parseColor(0xFF123456), 0xFF123456);
    });
  });

  test('reads an old-format document (string color, extra id field)', () {
    final subject = SubjectModel.fromMap('H4bl', {
      'colorValue': 'red',
      'createdAt': Timestamp.fromDate(DateTime(2026, 12, 1)),
      'id': 'H4bl',
      'name': 'JAVA',
    }).toEntity();

    expect(subject.id, 'H4bl');
    expect(subject.name, 'JAVA');
    expect(subject.colorValue, SubjectPalette.red);
    expect(subject.createdAt, DateTime(2026, 12, 1));
  });

  test('a pending server timestamp reads as a null createdAt', () {
    final subject = SubjectModel.fromMap('s1', {
      'name': 'Maths',
      'colorValue': SubjectPalette.blue,
      'createdAt': null,
    }).toEntity();

    expect(subject.createdAt, isNull);
  });

  test('writes name, int color and a server createdAt', () {
    const model = SubjectModel(
      id: 's1',
      name: 'Maths',
      colorValue: SubjectPalette.blue,
    );
    final map = model.toMap();
    expect(map['name'], 'Maths');
    expect(map['colorValue'], SubjectPalette.blue);
    expect(map['createdAt'], isA<FieldValue>());
    expect(map.containsKey('id'), isFalse);
  });
}
