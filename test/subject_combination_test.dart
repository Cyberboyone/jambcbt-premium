import 'package:flutter_test/flutter_test.dart';
import 'package:jamb_cbt/models/course_combination.dart';
import 'package:jamb_cbt/services/subject_combination_service.dart';

void main() {
  group('JAMB Subject Combination Checker Tests', () {
    final service = SubjectCombinationService.instance;
    final pool = SubjectCombinationService.subjectPool;
    final courses = service.getAllCourses();

    test('UTME subject pool is complete and unique', () {
      expect(pool.length, greaterThanOrEqualTo(16));
      expect(pool.toSet(), hasLength(pool.length));
      expect(pool, contains(SubjectCombinationService.compulsorySubject));
    });

    test('Catalog holds 50+ courses with unique ids and names', () {
      expect(courses.length, greaterThanOrEqualTo(50));
      expect(courses.map((c) => c.id).toSet(), hasLength(courses.length),
          reason: 'course ids must be unique');
      expect(courses.map((c) => c.course).toSet(), hasLength(courses.length),
          reason: 'course names must be unique');
      expect(courses.every((c) => c.faculty.trim().isNotEmpty), isTrue);
    });

    test('Every combination is 4 distinct pool subjects incl. Use of English',
        () {
      for (final course in courses) {
        expect(course.combinations, isNotEmpty, reason: course.id);
        for (final combo in course.combinations) {
          expect(combo, hasLength(4), reason: '${course.id}: $combo');
          expect(combo.toSet(), hasLength(4),
              reason: '${course.id}: duplicate subject in $combo');
          expect(combo, contains(SubjectCombinationService.compulsorySubject),
              reason: '${course.id}: $combo');
          for (final subject in combo) {
            expect(pool, contains(subject),
                reason: '${course.id}: "$subject" not in the UTME pool');
          }
        }
      }
    });

    test('matches() accepts its own combinations and rejects others', () {
      final medicine = courses.firstWhere((c) => c.id == 'medicine_surgery');
      const medicineSubjects = [
        'Use of English',
        'Biology',
        'Chemistry',
        'Physics',
      ];

      // Order must not matter.
      expect(medicine.matches(medicineSubjects), isTrue);
      expect(medicine.matches(medicineSubjects.reversed.toList()), isTrue);

      // Wrong mix / wrong size / duplicates are rejected.
      expect(
          medicine.matches(const [
            'Use of English',
            'Biology',
            'Chemistry',
            'Government',
          ]),
          isFalse);
      expect(medicine.matches(const ['Use of English', 'Biology']), isFalse);
      expect(
          medicine.matches(const [
            'Use of English',
            'Biology',
            'Biology',
            'Chemistry',
            'Physics',
          ]),
          isFalse);
    });

    test('matching() finds the right courses for a combination', () {
      const engineering = [
        'Use of English',
        'Mathematics',
        'Physics',
        'Chemistry',
      ];
      final hits = service.matching(engineering).map((c) => c.id).toSet();

      expect(hits, contains('mechanical_eng'));
      expect(hits, contains('computer_science'));
      expect(hits, contains('architecture'));
      expect(hits, isNot(contains('law')));
      expect(hits, isNot(contains('medicine_surgery')));

      // A language-only combination qualifies for nothing bundled.
      const languages = ['Use of English', 'French', 'Yoruba', 'Igbo'];
      expect(service.matching(languages), isEmpty);
    });

    test('missingFrom() reports exactly what a course still needs', () {
      final law = courses.firstWhere((c) => c.id == 'law');
      final missing = law.missingFrom(const [
        'Use of English',
        'Government',
        'Economics',
        'Commerce',
      ]);

      expect(missing, isNotEmpty);
      expect(missing.length, lessThanOrEqualTo(3));
      for (final subject in missing) {
        expect(law.combinations.any((combo) => combo.contains(subject)), isTrue,
            reason: '"$subject" should come from one of Law\'s combos');
      }

      // A perfect match reports nothing missing.
      expect(
          law.missingFrom(const [
            'Use of English',
            'Literature in English',
            'Government',
            'History',
          ]),
          isEmpty);
    });

    test('Famous gateways use the standard published combinations', () {
      CourseCombination byId(String id) =>
          courses.firstWhere((c) => c.id == id);

      expect(
          byId('medicine_surgery').matches(const [
            'Use of English',
            'Biology',
            'Chemistry',
            'Physics',
          ]),
          isTrue);
      expect(
          byId('law').matches(const [
            'Use of English',
            'Literature in English',
            'Government',
            'Christian Religious Knowledge',
          ]),
          isTrue);
      expect(
          byId('computer_science').matches(const [
            'Use of English',
            'Mathematics',
            'Physics',
            'Chemistry',
          ]),
          isTrue);
    });
  });
}
