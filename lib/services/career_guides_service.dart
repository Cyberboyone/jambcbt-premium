import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart' show rootBundle;

import '../models/career_guide.dart';

/// Loads the bundled faculty career guides from `assets/career_paths/`.
///
/// To add a guide: drop the JSON into `assets/career_paths/`, declare the
/// folder in `pubspec.yaml` (already done) and add its path to [assetPaths].
class CareerGuidesService {
  CareerGuidesService._();

  static final CareerGuidesService instance = CareerGuidesService._();

  /// The bundled faculty guide documents, in display order.
  static const List<String> assetPaths = [
    'assets/career_paths/faculty_of_health_sciences_career_paths_full.json',
    'assets/career_paths/faculty_of_law_career_paths_full.json',
    'assets/career_paths/faculty_of_engineering_career_paths_full.json',
    'assets/career_paths/faculty_of_computing_career_paths_full.json',
    'assets/career_paths/faculty_of_science_career_paths_full.json',
    'assets/career_paths/faculty_of_management_sciences_career_paths_full.json',
    'assets/career_paths/faculty_of_social_sciences_career_paths_full.json',
    'assets/career_paths/faculty_of_arts_career_paths_full.json',
    'assets/career_paths/faculty_of_education_career_paths_full.json',
    'assets/career_paths/faculty_of_agriculture_career_paths_full.json',
  ];

  List<FacultyGuide>? _cache;

  /// Parses one faculty document. Exposed for tests.
  static FacultyGuide parse(String assetPath, String raw) {
    final decoded = jsonDecodeSafe(raw);
    final map = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    final id = assetPath.split('/').last.replaceAll('.json', '');
    return FacultyGuide.fromJson(id, map);
  }

  /// JSON decode that never throws for callers that supply their own data.
  static Object? jsonDecodeSafe(String raw) {
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  /// Loads (and caches) every bundled guide. Individual broken files are
  /// skipped instead of failing the whole screen.
  Future<List<FacultyGuide>> load() async {
    if (_cache != null) return _cache!;
    final guides = <FacultyGuide>[];
    for (final path in assetPaths) {
      try {
        final raw = await rootBundle.loadString(path);
        final guide = parse(path, raw);
        if (guide.faculty.isNotEmpty) guides.add(guide);
      } catch (e) {
        debugPrint('[CareerGuides] failed to load $path: $e');
      }
    }
    _cache = guides;
    return guides;
  }

  /// Case-insensitive search across course names, departments and roles.
  /// Returns faculty/course pairs so callers can open the detail screen.
  static List<FacultyCourse> search(
      List<FacultyGuide> faculties, String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return const [];
    final results = <FacultyCourse>[];
    for (final faculty in faculties) {
      for (final course in faculty.courses) {
        final matches = course.course.toLowerCase().contains(needle) ||
            course.department.toLowerCase().contains(needle) ||
            course.careerPaths
                .any((role) => role.title.toLowerCase().contains(needle)) ||
            course.skills.any((s) => s.toLowerCase().contains(needle));
        if (matches) results.add(FacultyCourse(faculty, course));
      }
    }
    return results;
  }
}

/// A course together with the faculty guide it belongs to.
class FacultyCourse {
  final FacultyGuide faculty;
  final CourseGuide course;

  const FacultyCourse(this.faculty, this.course);
}
