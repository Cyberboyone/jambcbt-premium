import 'package:flutter/material.dart';
import '../config/routes.dart';
import '../config/theme.dart';
import '../models/course_combination.dart';
import '../services/entitlement_service.dart';
import '../services/subject_combination_service.dart';

/// Premium JAMB/UTME subject-combination checker.
///
/// Pick your four UTME subjects (Use of English is compulsory) and see
/// which bundled courses they qualify for, or check a course of interest
/// against its accepted combinations. Gated behind Premium: non-premium
/// users get the in-screen upgrade pitch (same pattern as Career Paths).
class SubjectCombinationScreen extends StatefulWidget {
  const SubjectCombinationScreen({super.key});

  @override
  State<SubjectCombinationScreen> createState() =>
      _SubjectCombinationScreenState();
}

class _SubjectCombinationScreenState extends State<SubjectCombinationScreen> {
  static const String _english = SubjectCombinationService.compulsorySubject;

  /// Slot 0 is locked to Use of English; slots 1-3 are free choices.
  final List<String?> _subjects = <String?>[_english, null, null, null];

  String? _courseId;
  late final List<CourseCombination> _courses =
      SubjectCombinationService.courses;
  late final List<CourseCombination> _sortedCourses = [..._courses]
    ..sort((a, b) => a.course.compareTo(b.course));

  @override
  void initState() {
    super.initState();
    EntitlementService.instance.addListener(_onEntitlementChanged);
  }

  /// Premium is checked in [build], so activating while this screen sits
  /// behind the upgrade page must trigger a re-check.
  void _onEntitlementChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    EntitlementService.instance.removeListener(_onEntitlementChanged);
    super.dispose();
  }

  bool get _complete => _subjects.every((s) => s != null);

  List<String> get _chosen =>
      _subjects.whereType<String>().toList(growable: false);

  CourseCombination? get _selectedCourse {
    final id = _courseId;
    if (id == null) return null;
    for (final course in _courses) {
      if (course.id == id) return course;
    }
    return null;
  }

  /// Pool minus subjects already chosen in the other slots (no duplicates).
  List<String> _availableFor(int slot) {
    return SubjectCombinationService.subjectPool.where((s) {
      if (slot == 0) return false; // English lives in slot 0 only.
      if (_subjects[slot] == s) return true;
      for (var i = 0; i < _subjects.length; i++) {
        if (i != slot && _subjects[i] == s) return false;
      }
      return true;
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final isPremium = EntitlementService.instance.isPremium;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Subject Checker',
          style:
              TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: isPremium ? _buildChecker() : _buildLocked(context),
      ),
    );
  }

  // --- Paywall ---------------------------------------------------------------

  Widget _buildLocked(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(26.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80.0,
              height: 80.0,
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.lock_outline_rounded,
                  color: AppColors.accent, size: 40.0),
            ),
            const SizedBox(height: 20.0),
            Text(
              'Subject Combination Checker is a Premium feature',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 20.0,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8.0),
            Text(
              'Pick your four UTME subjects and instantly see which of '
              'our 50+ courses they qualify for — plus exactly what is '
              'missing for the course you want.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 13.5, color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 28.0),
            SizedBox(
              width: double.infinity,
              height: 52.0,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.activation).then((_) {
                    if (mounted) setState(() {});
                  });
                },
                icon: const Icon(Icons.workspace_premium_rounded),
                label: const Text(
                  'Unlock Premium (₦1,000 One-Time)',
                  style: TextStyle(fontSize: 15.0, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.0)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Checker ----------------------------------------------------------------

  Widget _buildChecker() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 24.0),
      children: [
        Text(
          'Pick your four UTME subjects to see which courses they unlock, '
          'or choose a course of interest to check against its '
          'requirements.',
          style: TextStyle(
              fontSize: 12.5, color: AppColors.textSecondary, height: 1.4),
        ),
        const SizedBox(height: 12.0),
        _buildSubjectsCard(),
        const SizedBox(height: 12.0),
        _buildCourseCard(),
        const SizedBox(height: 16.0),
        ..._buildResults(),
        const SizedBox(height: 16.0),
        Text(
          'Indicative only — subject requirements change between years and '
          'schools. Always confirm your combination against the current '
          'official JAMB/UTME brochure before registering.',
          style: TextStyle(
              fontSize: 10.5, color: AppColors.textMuted, height: 1.4),
        ),
      ],
    );
  }

  Widget _sectionCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.glassBg,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
                color: AppColors.primary),
          ),
          const SizedBox(height: 12.0),
          child,
        ],
      ),
    );
  }

  Widget _buildSubjectsCard() {
    return _sectionCard(
      title: 'My UTME subjects',
      child: Column(
        children: [
          // Compulsory slot — Use of English is fixed for every candidate.
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(horizontal: 12.0, vertical: 14.0),
            decoration: BoxDecoration(
              color: AppColors.correctLight,
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(color: AppColors.correct.withOpacity(0.4)),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: AppColors.correct, size: 18.0),
                const SizedBox(width: 10.0),
                Expanded(
                  child: Text(
                    _english,
                    style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary),
                  ),
                ),
                Text(
                  'COMPULSORY',
                  style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.correct),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10.0),
          for (var slot = 1; slot < 4; slot++) ...[
            DropdownButtonFormField<String>(
              value: _subjects[slot],
              isExpanded: true,
              style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary),
              dropdownColor: AppColors.surface,
              decoration: InputDecoration(
                labelText: 'Subject $slot',
                labelStyle:
                    TextStyle(fontSize: 12.0, color: AppColors.textMuted),
                filled: true,
                fillColor: AppColors.surface,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12.0, vertical: 14.0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
              items: [
                DropdownMenuItem<String>(
                  value: null,
                  child: Text('Choose subject $slot',
                      style: TextStyle(
                          fontSize: 13.0, color: AppColors.textMuted)),
                ),
                for (final subject in _availableFor(slot))
                  DropdownMenuItem<String>(
                    value: subject,
                    child: Text(subject,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 13.0, color: AppColors.textPrimary)),
                  ),
              ],
              onChanged: (value) => setState(() => _subjects[slot] = value),
            ),
            if (slot < 3) const SizedBox(height: 10.0),
          ],
        ],
      ),
    );
  }

  Widget _buildCourseCard() {
    return _sectionCard(
      title: 'Course of interest (optional)',
      child: DropdownButtonFormField<String>(
        value: _courseId,
        isExpanded: true,
        style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary),
        dropdownColor: AppColors.surface,
        decoration: InputDecoration(
          labelText: 'Check against a specific course',
          labelStyle: TextStyle(fontSize: 12.0, color: AppColors.textMuted),
          filled: true,
          fillColor: AppColors.surface,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12.0, vertical: 14.0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.0),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
        ),
        items: [
          DropdownMenuItem<String>(
            value: null,
            child: Text('Any course — show what I qualify for',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13.0, color: AppColors.textMuted)),
          ),
          for (final course in _sortedCourses)
            DropdownMenuItem<String>(
              value: course.id,
              child: Text(course.course,
                  overflow: TextOverflow.ellipsis,
                  style:
                      TextStyle(fontSize: 13.0, color: AppColors.textPrimary)),
            ),
        ],
        onChanged: (value) => setState(() => _courseId = value),
      ),
    );
  }

  // --- Results -----------------------------------------------------------------

  List<Widget> _buildResults() {
    if (!_complete) {
      return [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18.0),
          decoration: BoxDecoration(
            color: AppColors.glassBg,
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Row(
            children: [
              Icon(Icons.touch_app_rounded,
                  color: AppColors.textMuted, size: 22.0),
              const SizedBox(width: 10.0),
              Expanded(
                child: Text(
                  'Choose all four subjects above to see your results.',
                  style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                      height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ];
    }

    final chosen = _chosen;
    final matches = SubjectCombinationService.instance.matching(chosen)
      ..sort((a, b) => a.course.compareTo(b.course));
    final selected = _selectedCourse;
    final widgets = <Widget>[];

    if (selected != null) {
      widgets.add(_buildVerdict(selected, chosen));
      widgets.add(const SizedBox(height: 12.0));
    }

    widgets.add(
      Text(
        'Your combination qualifies for ${matches.length} '
        'of ${_courses.length} courses',
        style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 13.5,
            color: AppColors.primary),
      ),
    );
    widgets.add(const SizedBox(height: 8.0));

    if (matches.isEmpty) {
      widgets.add(Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: AppColors.glassBg,
          borderRadius: BorderRadius.circular(14.0),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Text(
          'No bundled course matches this exact combination — try swapping '
          'one of your subjects above.',
          style: TextStyle(
              fontSize: 12.5, color: AppColors.textSecondary, height: 1.4),
        ),
      ));
    } else {
      for (final course in matches) {
        widgets.add(_buildMatchTile(course));
      }
    }

    return widgets;
  }

  Widget _buildVerdict(CourseCombination course, List<String> chosen) {
    final ok = course.matches(chosen);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: ok
            ? AppColors.correctLight
            : AppColors.destructive.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: ok
              ? AppColors.correct.withOpacity(0.45)
              : AppColors.destructive.withOpacity(0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: ok ? AppColors.correct : AppColors.destructive,
                size: 22.0,
              ),
              const SizedBox(width: 10.0),
              Expanded(
                child: Text(
                  ok
                      ? 'Accepted for ${course.course}'
                      : 'Not a match for ${course.course}',
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14.0,
                      color: ok ? AppColors.correct : AppColors.destructive),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          Text(
            'Accepted combination${course.combinations.length > 1 ? 's' : ''}:',
            style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12.0,
                color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8.0),
          for (final combo in course.combinations)
            _comboRow(course, combo, chosen),
        ],
      ),
    );
  }

  Widget _comboRow(
      CourseCombination course, List<String> combo, List<String> chosen) {
    final comboSet = combo.toSet();
    final chosenSet = chosen.toSet();
    final hit =
        comboSet.length == chosenSet.length && chosenSet.containsAll(comboSet);
    final missing = course.missingFrom(chosen);

    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            hit ? Icons.check_rounded : Icons.close_rounded,
            size: 15.0,
            color: hit ? AppColors.correct : AppColors.destructive,
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  combo.join(' · '),
                  style: TextStyle(
                      fontSize: 12.0,
                      height: 1.35,
                      color: AppColors.textSecondary,
                      decoration: hit ? null : TextDecoration.lineThrough,
                      decorationColor: AppColors.textMuted),
                ),
                if (!hit && missing.isNotEmpty)
                  Text(
                    'Missing: ${missing.join(', ')}',
                    style: TextStyle(
                        fontSize: 11.0,
                        fontWeight: FontWeight.w700,
                        color: AppColors.destructive),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchTile(CourseCombination course) {
    final isSelected = course.id == _courseId;

    return GestureDetector(
      onTap: () => setState(() => _courseId = course.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8.0),
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 11.0),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withOpacity(0.10)
              : AppColors.glassBg,
          borderRadius: BorderRadius.circular(13.0),
          border: Border.all(
            color: isSelected
                ? AppColors.primary.withOpacity(0.5)
                : AppColors.glassBorder,
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.school_rounded,
                color: AppColors.primary, size: 18.0),
            const SizedBox(width: 10.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.course,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 13.0,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary),
                  ),
                  Text(
                    course.faculty,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: AppColors.textMuted, size: 18.0),
          ],
        ),
      ),
    );
  }
}
