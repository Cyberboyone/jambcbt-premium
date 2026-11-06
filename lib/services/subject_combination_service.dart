import '../models/course_combination.dart';

/// Bundled JAMB/UTME subject-combination data.
///
/// The subject pool is JAMB's UTME subject list; each course carries the
/// commonly published combinations for it. This is indicative guidance —
/// candidates are pointed at the official JAMB brochure in the UI.
///
/// To add a course: append a [CourseCombination] to [courses] (unique id,
/// 4-subject combinations that all include Use of English) and extend
/// `test/subject_combination_test.dart`'s expectations if needed.
class SubjectCombinationService {
  static final SubjectCombinationService instance =
      SubjectCombinationService._internal();
  factory SubjectCombinationService() => instance;
  SubjectCombinationService._internal();

  /// JAMB's compulsory UTME subject.
  static const String compulsorySubject = 'Use of English';

  /// The UTME subject pool a candidate picks their 4 subjects from.
  static const List<String> subjectPool = <String>[
    'Use of English',
    'Mathematics',
    'Physics',
    'Chemistry',
    'Biology',
    'Agricultural Science',
    'Geography',
    'Economics',
    'Government',
    'Literature in English',
    'Commerce',
    'Christian Religious Knowledge',
    'Islamic Studies',
    'History',
    'French',
    'Yoruba',
    'Igbo',
    'Hausa',
  ];

  /// Every bundled course with its accepted combinations.
  static const List<CourseCombination> courses = <CourseCombination>[
    // ── Medicine & Health Sciences ──
    CourseCombination(
      id: 'medicine_surgery',
      course: 'Medicine & Surgery',
      faculty: 'Medicine & Health Sciences',
      combinations: [
        ['Use of English', 'Biology', 'Chemistry', 'Physics'],
      ],
    ),
    CourseCombination(
      id: 'dentistry',
      course: 'Dentistry',
      faculty: 'Medicine & Health Sciences',
      combinations: [
        ['Use of English', 'Biology', 'Chemistry', 'Physics'],
      ],
    ),
    CourseCombination(
      id: 'nursing',
      course: 'Nursing Science',
      faculty: 'Medicine & Health Sciences',
      combinations: [
        ['Use of English', 'Biology', 'Chemistry', 'Physics'],
      ],
    ),
    CourseCombination(
      id: 'pharmacy',
      course: 'Pharmacy',
      faculty: 'Medicine & Health Sciences',
      combinations: [
        ['Use of English', 'Biology', 'Chemistry', 'Physics'],
      ],
    ),
    CourseCombination(
      id: 'medical_lab',
      course: 'Medical Laboratory Science',
      faculty: 'Medicine & Health Sciences',
      combinations: [
        ['Use of English', 'Biology', 'Chemistry', 'Physics'],
      ],
    ),
    CourseCombination(
      id: 'physiotherapy',
      course: 'Physiotherapy',
      faculty: 'Medicine & Health Sciences',
      combinations: [
        ['Use of English', 'Biology', 'Chemistry', 'Physics'],
      ],
    ),
    CourseCombination(
      id: 'radiography',
      course: 'Radiography',
      faculty: 'Medicine & Health Sciences',
      combinations: [
        ['Use of English', 'Biology', 'Chemistry', 'Physics'],
      ],
    ),
    CourseCombination(
      id: 'biochemistry',
      course: 'Biochemistry',
      faculty: 'Medicine & Health Sciences',
      combinations: [
        ['Use of English', 'Biology', 'Chemistry', 'Physics'],
      ],
    ),
    CourseCombination(
      id: 'microbiology',
      course: 'Microbiology',
      faculty: 'Medicine & Health Sciences',
      combinations: [
        ['Use of English', 'Biology', 'Chemistry', 'Physics'],
      ],
    ),
    CourseCombination(
      id: 'anatomy',
      course: 'Anatomy',
      faculty: 'Medicine & Health Sciences',
      combinations: [
        ['Use of English', 'Biology', 'Chemistry', 'Physics'],
      ],
    ),
    CourseCombination(
      id: 'physiology',
      course: 'Physiology',
      faculty: 'Medicine & Health Sciences',
      combinations: [
        ['Use of English', 'Biology', 'Chemistry', 'Physics'],
      ],
    ),
    CourseCombination(
      id: 'nutrition_dietetics',
      course: 'Nutrition & Dietetics',
      faculty: 'Medicine & Health Sciences',
      combinations: [
        ['Use of English', 'Biology', 'Chemistry', 'Physics'],
      ],
    ),

    // ── Engineering & Technology ──
    CourseCombination(
      id: 'mechanical_eng',
      course: 'Mechanical Engineering',
      faculty: 'Engineering & Technology',
      combinations: [
        ['Use of English', 'Mathematics', 'Physics', 'Chemistry'],
      ],
    ),
    CourseCombination(
      id: 'civil_eng',
      course: 'Civil Engineering',
      faculty: 'Engineering & Technology',
      combinations: [
        ['Use of English', 'Mathematics', 'Physics', 'Chemistry'],
      ],
    ),
    CourseCombination(
      id: 'electrical_eng',
      course: 'Electrical / Electronic Engineering',
      faculty: 'Engineering & Technology',
      combinations: [
        ['Use of English', 'Mathematics', 'Physics', 'Chemistry'],
      ],
    ),
    CourseCombination(
      id: 'computer_eng',
      course: 'Computer Engineering',
      faculty: 'Engineering & Technology',
      combinations: [
        ['Use of English', 'Mathematics', 'Physics', 'Chemistry'],
      ],
    ),
    CourseCombination(
      id: 'chemical_eng',
      course: 'Chemical Engineering',
      faculty: 'Engineering & Technology',
      combinations: [
        ['Use of English', 'Mathematics', 'Physics', 'Chemistry'],
      ],
    ),
    CourseCombination(
      id: 'petroleum_eng',
      course: 'Petroleum Engineering',
      faculty: 'Engineering & Technology',
      combinations: [
        ['Use of English', 'Mathematics', 'Physics', 'Chemistry'],
      ],
    ),
    CourseCombination(
      id: 'mechatronic_eng',
      course: 'Mechatronic Engineering',
      faculty: 'Engineering & Technology',
      combinations: [
        ['Use of English', 'Mathematics', 'Physics', 'Chemistry'],
      ],
    ),
    CourseCombination(
      id: 'agricultural_eng',
      course: 'Agricultural Engineering',
      faculty: 'Engineering & Technology',
      combinations: [
        ['Use of English', 'Mathematics', 'Physics', 'Chemistry'],
      ],
    ),
    CourseCombination(
      id: 'biomedical_eng',
      course: 'Biomedical Engineering',
      faculty: 'Engineering & Technology',
      combinations: [
        ['Use of English', 'Mathematics', 'Physics', 'Chemistry'],
      ],
    ),
    CourseCombination(
      id: 'architecture',
      course: 'Architecture',
      faculty: 'Engineering & Technology',
      combinations: [
        ['Use of English', 'Mathematics', 'Physics', 'Chemistry'],
        ['Use of English', 'Mathematics', 'Physics', 'Geography'],
      ],
    ),

    // ── Science & Computing ──
    CourseCombination(
      id: 'computer_science',
      course: 'Computer Science',
      faculty: 'Science & Computing',
      combinations: [
        ['Use of English', 'Mathematics', 'Physics', 'Chemistry'],
        ['Use of English', 'Mathematics', 'Physics', 'Economics'],
      ],
    ),
    CourseCombination(
      id: 'cyber_security',
      course: 'Cyber Security',
      faculty: 'Science & Computing',
      combinations: [
        ['Use of English', 'Mathematics', 'Physics', 'Chemistry'],
        ['Use of English', 'Mathematics', 'Physics', 'Economics'],
      ],
    ),
    CourseCombination(
      id: 'software_engineering',
      course: 'Software Engineering',
      faculty: 'Science & Computing',
      combinations: [
        ['Use of English', 'Mathematics', 'Physics', 'Chemistry'],
        ['Use of English', 'Mathematics', 'Physics', 'Economics'],
      ],
    ),
    CourseCombination(
      id: 'mathematics',
      course: 'Mathematics',
      faculty: 'Science & Computing',
      combinations: [
        ['Use of English', 'Mathematics', 'Physics', 'Chemistry'],
        ['Use of English', 'Mathematics', 'Physics', 'Geography'],
        ['Use of English', 'Mathematics', 'Physics', 'Economics'],
      ],
    ),
    CourseCombination(
      id: 'physics',
      course: 'Physics',
      faculty: 'Science & Computing',
      combinations: [
        ['Use of English', 'Mathematics', 'Physics', 'Chemistry'],
      ],
    ),
    CourseCombination(
      id: 'chemistry',
      course: 'Chemistry',
      faculty: 'Science & Computing',
      combinations: [
        ['Use of English', 'Mathematics', 'Physics', 'Chemistry'],
        ['Use of English', 'Chemistry', 'Physics', 'Biology'],
      ],
    ),
    CourseCombination(
      id: 'biology',
      course: 'Biology',
      faculty: 'Science & Computing',
      combinations: [
        ['Use of English', 'Biology', 'Chemistry', 'Physics'],
      ],
    ),
    CourseCombination(
      id: 'geology',
      course: 'Geology',
      faculty: 'Science & Computing',
      combinations: [
        ['Use of English', 'Mathematics', 'Physics', 'Chemistry'],
      ],
    ),

    // ── Agriculture & Environmental Sciences ──
    CourseCombination(
      id: 'agriculture',
      course: 'Agriculture',
      faculty: 'Agriculture & Environmental Sciences',
      combinations: [
        ['Use of English', 'Agricultural Science', 'Chemistry', 'Biology'],
        ['Use of English', 'Agricultural Science', 'Chemistry', 'Physics'],
      ],
    ),
    CourseCombination(
      id: 'animal_science',
      course: 'Animal Science',
      faculty: 'Agriculture & Environmental Sciences',
      combinations: [
        ['Use of English', 'Agricultural Science', 'Chemistry', 'Biology'],
        ['Use of English', 'Agricultural Science', 'Chemistry', 'Physics'],
      ],
    ),
    CourseCombination(
      id: 'crop_science',
      course: 'Crop Science',
      faculty: 'Agriculture & Environmental Sciences',
      combinations: [
        ['Use of English', 'Agricultural Science', 'Chemistry', 'Biology'],
        ['Use of English', 'Agricultural Science', 'Chemistry', 'Physics'],
      ],
    ),
    CourseCombination(
      id: 'soil_science',
      course: 'Soil Science',
      faculty: 'Agriculture & Environmental Sciences',
      combinations: [
        ['Use of English', 'Agricultural Science', 'Chemistry', 'Biology'],
        ['Use of English', 'Agricultural Science', 'Chemistry', 'Physics'],
      ],
    ),
    CourseCombination(
      id: 'estate_management',
      course: 'Estate Management',
      faculty: 'Agriculture & Environmental Sciences',
      combinations: [
        ['Use of English', 'Mathematics', 'Geography', 'Economics'],
      ],
    ),
    CourseCombination(
      id: 'urban_regional_planning',
      course: 'Urban & Regional Planning',
      faculty: 'Agriculture & Environmental Sciences',
      combinations: [
        ['Use of English', 'Mathematics', 'Geography', 'Economics'],
      ],
    ),
    CourseCombination(
      id: 'geography',
      course: 'Geography',
      faculty: 'Agriculture & Environmental Sciences',
      combinations: [
        ['Use of English', 'Mathematics', 'Geography', 'Economics'],
        ['Use of English', 'Mathematics', 'Geography', 'Physics'],
      ],
    ),

    // ── Law & Humanities ──
    CourseCombination(
      id: 'law',
      course: 'Law',
      faculty: 'Law & Humanities',
      combinations: [
        [
          'Use of English',
          'Literature in English',
          'Government',
          'Christian Religious Knowledge'
        ],
        [
          'Use of English',
          'Literature in English',
          'Government',
          'Islamic Studies'
        ],
        ['Use of English', 'Literature in English', 'Government', 'History'],
      ],
    ),
    CourseCombination(
      id: 'english_literary_studies',
      course: 'English & Literary Studies',
      faculty: 'Law & Humanities',
      combinations: [
        ['Use of English', 'Literature in English', 'Government', 'History'],
        [
          'Use of English',
          'Literature in English',
          'Government',
          'Christian Religious Knowledge'
        ],
      ],
    ),
    CourseCombination(
      id: 'history',
      course: 'History',
      faculty: 'Law & Humanities',
      combinations: [
        ['Use of English', 'History', 'Government', 'Literature in English'],
        [
          'Use of English',
          'History',
          'Government',
          'Christian Religious Knowledge'
        ],
      ],
    ),
    CourseCombination(
      id: 'french',
      course: 'French',
      faculty: 'Law & Humanities',
      combinations: [
        ['Use of English', 'French', 'Literature in English', 'Government'],
        ['Use of English', 'French', 'Literature in English', 'History'],
      ],
    ),

    // ── Social Sciences ──
    CourseCombination(
      id: 'political_science',
      course: 'Political Science',
      faculty: 'Social Sciences',
      combinations: [
        ['Use of English', 'Government', 'Economics', 'Literature in English'],
        ['Use of English', 'Government', 'Economics', 'History'],
        ['Use of English', 'Government', 'Economics', 'Commerce'],
      ],
    ),
    CourseCombination(
      id: 'economics',
      course: 'Economics',
      faculty: 'Social Sciences',
      combinations: [
        ['Use of English', 'Mathematics', 'Economics', 'Government'],
        ['Use of English', 'Mathematics', 'Economics', 'Commerce'],
        ['Use of English', 'Mathematics', 'Economics', 'Geography'],
      ],
    ),
    CourseCombination(
      id: 'international_relations',
      course: 'International Relations',
      faculty: 'Social Sciences',
      combinations: [
        ['Use of English', 'Government', 'Economics', 'History'],
        ['Use of English', 'Government', 'Economics', 'Literature in English'],
      ],
    ),
    CourseCombination(
      id: 'public_administration',
      course: 'Public Administration',
      faculty: 'Social Sciences',
      combinations: [
        ['Use of English', 'Government', 'Economics', 'Literature in English'],
        ['Use of English', 'Government', 'Economics', 'Commerce'],
      ],
    ),
    CourseCombination(
      id: 'sociology',
      course: 'Sociology',
      faculty: 'Social Sciences',
      combinations: [
        ['Use of English', 'Government', 'Economics', 'Literature in English'],
        ['Use of English', 'Government', 'Economics', 'History'],
      ],
    ),

    // ── Business & Management ──
    CourseCombination(
      id: 'accounting',
      course: 'Accounting',
      faculty: 'Business & Management',
      combinations: [
        ['Use of English', 'Mathematics', 'Economics', 'Commerce'],
        ['Use of English', 'Mathematics', 'Economics', 'Government'],
      ],
    ),
    CourseCombination(
      id: 'banking_finance',
      course: 'Banking & Finance',
      faculty: 'Business & Management',
      combinations: [
        ['Use of English', 'Mathematics', 'Economics', 'Commerce'],
        ['Use of English', 'Mathematics', 'Economics', 'Government'],
      ],
    ),
    CourseCombination(
      id: 'business_administration',
      course: 'Business Administration',
      faculty: 'Business & Management',
      combinations: [
        ['Use of English', 'Mathematics', 'Economics', 'Commerce'],
        ['Use of English', 'Mathematics', 'Economics', 'Government'],
      ],
    ),
    CourseCombination(
      id: 'marketing',
      course: 'Marketing',
      faculty: 'Business & Management',
      combinations: [
        ['Use of English', 'Mathematics', 'Economics', 'Commerce'],
        ['Use of English', 'Commerce', 'Economics', 'Government'],
      ],
    ),

    // ── Education ──
    CourseCombination(
      id: 'education_biology',
      course: 'Education & Biology',
      faculty: 'Education',
      combinations: [
        ['Use of English', 'Biology', 'Chemistry', 'Physics'],
      ],
    ),
    CourseCombination(
      id: 'education_mathematics',
      course: 'Education & Mathematics',
      faculty: 'Education',
      combinations: [
        ['Use of English', 'Mathematics', 'Physics', 'Chemistry'],
      ],
    ),
    CourseCombination(
      id: 'education_english',
      course: 'Education & English',
      faculty: 'Education',
      combinations: [
        ['Use of English', 'Literature in English', 'Government', 'History'],
        [
          'Use of English',
          'Literature in English',
          'Government',
          'Christian Religious Knowledge'
        ],
      ],
    ),
  ];

  List<CourseCombination> getAllCourses() => courses;

  /// Courses whose accepted combinations include exactly [subjects].
  List<CourseCombination> matching(List<String> subjects) =>
      courses.where((c) => c.matches(subjects)).toList(growable: false);
}
