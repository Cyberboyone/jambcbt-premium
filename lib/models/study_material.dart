enum MaterialCategory {
  volume,
  pastQuestion,
  postUtme,
}

/// Represents an offline study material, past question paper, or Post-UTME guide.
class StudyMaterial {
  final String id;
  final String title;
  final String subtitle;
  final String subject;
  final String assetPath;
  final MaterialCategory category;
  final String? institution;
  final bool isPremiumOnly;
  final String fileSize;
  final String tag;

  const StudyMaterial({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.subject,
    required this.assetPath,
    required this.category,
    this.institution,
    this.isPremiumOnly = true,
    this.fileSize = '1 MB',
    this.tag = 'JAMB',
  });

  String get categoryDisplay {
    switch (category) {
      case MaterialCategory.volume:
        return 'Syllabus Volume';
      case MaterialCategory.pastQuestion:
        return 'Past Question';
      case MaterialCategory.postUtme:
        return 'Post-UTME';
    }
  }
}
