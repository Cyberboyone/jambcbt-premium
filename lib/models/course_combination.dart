/// A JAMB/UTME course and the subject combinations that qualify a candidate
/// for it (indicative data — the official brochure always wins).
class CourseCombination {
  final String id;
  final String course;
  final String faculty;

  /// Accepted 4-subject UTME combinations. Every combination includes
  /// Use of English (JAMB's compulsory subject).
  final List<List<String>> combinations;

  const CourseCombination({
    required this.id,
    required this.course,
    required this.faculty,
    required this.combinations,
  });

  /// True when [subjects] (exactly 4 distinct subjects, any order) equals
  /// one of the accepted combinations.
  bool matches(List<String> subjects) {
    if (subjects.length != 4) return false;
    final chosen = subjects.toSet();
    if (chosen.length != 4) return false;
    return combinations.any((combo) {
      if (combo.length != 4) return false;
      final need = combo.toSet();
      return chosen.containsAll(need) && need.containsAll(chosen);
    });
  }

  /// Subjects from the closest accepted combination that [subjects] lacks.
  /// Empty when the combination matches (or nothing is selected yet).
  List<String> missingFrom(List<String> subjects) {
    if (subjects.isEmpty) return const [];
    final chosen = subjects.toSet();
    List<String>? best;
    for (final combo in combinations) {
      final missing =
          combo.where((s) => !chosen.contains(s)).toList(growable: false);
      if (best == null || missing.length < best.length) best = missing;
      if (missing.isEmpty) return const [];
    }
    return best ?? const [];
  }
}
