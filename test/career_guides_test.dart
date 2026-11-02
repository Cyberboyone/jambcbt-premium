import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jamb_cbt/models/career_guide.dart';
import 'package:jamb_cbt/services/career_guides_service.dart';

void main() {
  group('Career Guides', () {
    List<FacultyGuide> loadAll() {
      final guides = <FacultyGuide>[];
      for (final path in CareerGuidesService.assetPaths) {
        final file = File(path);
        expect(file.existsSync(), isTrue,
            reason: 'bundled guide missing: $path');
        guides.add(CareerGuidesService.parse(path, file.readAsStringSync()));
      }
      return guides;
    }

    test('all bundled faculty guides exist and parse', () {
      final guides = loadAll();
      expect(guides.length, CareerGuidesService.assetPaths.length);
      for (final guide in guides) {
        expect(guide.faculty, isNotEmpty, reason: guide.id);
        expect(guide.courses, isNotEmpty, reason: guide.id);
        expect(guide.disclaimer, isNotEmpty, reason: guide.id);
      }
    });

    test('every course is complete: name, overview, roles and skills', () {
      for (final guide in loadAll()) {
        for (final course in guide.courses) {
          final label = '${guide.id}/${course.id}';
          expect(course.course, isNotEmpty, reason: label);
          expect(course.overview, isNotEmpty, reason: label);
          expect(course.entryRequirements, isNotEmpty, reason: label);
          expect(course.careerPaths, isNotEmpty, reason: label);
          expect(course.skills, isNotEmpty, reason: label);
          for (final role in course.careerPaths) {
            expect(role.title, isNotEmpty, reason: label);
          }
        }
      }
    });

    test('course ids are unique across all faculties', () {
      final ids = <String>{};
      for (final guide in loadAll()) {
        for (final course in guide.courses) {
          expect(ids.add(course.id), isTrue,
              reason: 'duplicate course id: ${course.id}');
        }
      }
      expect(ids.length, greaterThanOrEqualTo(70));
    });

    test('search finds a course by its own name', () {
      final guides = loadAll();
      final first = guides.first.courses.first;
      final results = CareerGuidesService.search(guides, first.course);
      expect(results, isNotEmpty);
      expect(
        results.any((item) =>
            item.course.id == first.id && item.faculty.id == guides.first.id),
        isTrue,
      );
    });

    test('search is case-insensitive and matches roles too', () {
      final guides = loadAll();
      final roleTitle = guides
          .expand((g) => g.courses)
          .expand((c) => c.careerPaths)
          .first
          .title;
      final results =
          CareerGuidesService.search(guides, roleTitle.toUpperCase());
      expect(results, isNotEmpty);
      expect(CareerGuidesService.search(guides, '   '), isEmpty);
    });

    test('JSON files are valid UTF-8 documents', () {
      for (final path in CareerGuidesService.assetPaths) {
        final raw = File(path).readAsStringSync();
        final decoded = jsonDecode(raw);
        expect(decoded, isA<Map<String, dynamic>>(), reason: path);
      }
    });
  });
}
