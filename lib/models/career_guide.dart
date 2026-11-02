/// Career guidance content bundled from the faculty career guides
/// (`assets/career_paths/*.json`).
///
/// Hierarchy: [FacultyGuide] → [CourseGuide] → [CareerRole].
/// Parsing is deliberately tolerant: missing fields fall back to empty
/// values so the guides can be updated or extended without code changes.
library;

String _str(Map<String, dynamic> json, String key) {
  final v = json[key];
  return v is String ? v : '';
}

int _int(Map<String, dynamic> json, String key) {
  final v = json[key];
  return v is int ? v : 0;
}

List<String> _strList(Map<String, dynamic> json, String key) {
  final v = json[key];
  return v is List ? v.whereType<String>().toList() : const <String>[];
}

Map<String, dynamic> _map(Object? v) =>
    v is Map<String, dynamic> ? v : const <String, dynamic>{};

/// A job role a course can lead to, with salary and requirement notes.
class CareerRole {
  final String title;
  final List<String> sectors;
  final String salaryEntry;
  final String salaryExperienced;
  final String requirements;
  final String notes;

  const CareerRole({
    required this.title,
    required this.sectors,
    required this.salaryEntry,
    required this.salaryExperienced,
    required this.requirements,
    required this.notes,
  });

  factory CareerRole.fromJson(Map<String, dynamic> json) {
    final salary = _map(json['salary_ngn_monthly']);
    return CareerRole(
      title: _str(json, 'title'),
      sectors: _strList(json, 'sectors'),
      salaryEntry: _str(salary, 'entry'),
      salaryExperienced: _str(salary, 'experienced'),
      requirements: _str(json, 'requirements'),
      notes: _str(json, 'notes'),
    );
  }

  /// True when any salary figure is present.
  bool get hasSalary => salaryEntry.isNotEmpty || salaryExperienced.isNotEmpty;
}

/// One degree programme inside a faculty guide.
class CourseGuide {
  final String id;
  final String course;
  final String department;
  final int durationYears;
  final String entryRequirements;
  final String overview;
  final List<CareerRole> careerPaths;
  final List<String> skills;
  final String furtherStudy;
  final List<String> advice;

  const CourseGuide({
    required this.id,
    required this.course,
    required this.department,
    required this.durationYears,
    required this.entryRequirements,
    required this.overview,
    required this.careerPaths,
    required this.skills,
    required this.furtherStudy,
    required this.advice,
  });

  factory CourseGuide.fromJson(Map<String, dynamic> json) {
    final rawRoles = json['career_paths'];
    final roles = rawRoles is List
        ? rawRoles
            .whereType<Map<String, dynamic>>()
            .map(CareerRole.fromJson)
            .toList()
        : <CareerRole>[];
    return CourseGuide(
      id: _str(json, 'id'),
      course: _str(json, 'course'),
      department: _str(json, 'department'),
      durationYears: _int(json, 'duration_years'),
      entryRequirements: _str(json, 'entry_requirements'),
      overview: _str(json, 'overview'),
      careerPaths: roles,
      skills: _strList(json, 'skills'),
      furtherStudy: _str(json, 'further_study'),
      advice: _strList(json, 'advice'),
    );
  }
}

/// A faculty-level career guide document.
class FacultyGuide {
  /// Asset-derived identifier, e.g. `faculty_of_law_career_paths_full`.
  final String id;
  final String faculty;
  final String intro;
  final String generalEntryRequirements;
  final String nationalService;
  final String salaryNote;
  final String disclaimer;
  final List<String> generalAdvice;
  final List<CourseGuide> courses;

  const FacultyGuide({
    required this.id,
    required this.faculty,
    required this.intro,
    required this.generalEntryRequirements,
    required this.nationalService,
    required this.salaryNote,
    required this.disclaimer,
    required this.generalAdvice,
    required this.courses,
  });

  factory FacultyGuide.fromJson(String id, Map<String, dynamic> json) {
    final courses = json['courses'] is List
        ? (json['courses'] as List)
            .whereType<Map<String, dynamic>>()
            .map(CourseGuide.fromJson)
            .toList()
        : <CourseGuide>[];
    return FacultyGuide(
      id: id,
      faculty: _str(json, 'faculty'),
      intro: _str(json, 'intro'),
      generalEntryRequirements: _str(json, 'general_entry_requirements'),
      nationalService: _str(json, 'national_service'),
      salaryNote: _str(json, 'salary_note'),
      disclaimer: _str(json, 'disclaimer'),
      generalAdvice: _strList(json, 'general_advice'),
      courses: courses,
    );
  }

  /// Total job roles across all courses in this faculty.
  int get roleCount =>
      courses.fold(0, (sum, course) => sum + course.careerPaths.length);
}
