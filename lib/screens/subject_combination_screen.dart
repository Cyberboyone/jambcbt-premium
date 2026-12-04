import 'package:flutter/material.dart';

import '../config/theme.dart';
import '../models/course_combination.dart';
import '../services/subject_combination_service.dart';
import '../widgets/ad_banner.dart';

/// Course-first JAMB/UTME subject checker.
///
/// The student only chooses the course they want to study. The screen then
/// shows the accepted UTME subject combinations, what is compulsory, and
/// practical advice. No subject-picking puzzle.
class SubjectCombinationScreen extends StatefulWidget {
  const SubjectCombinationScreen({super.key});

  @override
  State<SubjectCombinationScreen> createState() =>
      _SubjectCombinationScreenState();
}

class _SubjectCombinationScreenState extends State<SubjectCombinationScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<CourseCombination> _courses = [
    ...SubjectCombinationService.courses,
  ]..sort((a, b) => a.course.compareTo(b.course));

  CourseCombination? _selected;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      if (!mounted) return;
      setState(() => _query = _searchController.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CourseCombination> get _filtered {
    if (_query.isEmpty) return _courses;
    return _courses.where((course) {
      return course.course.toLowerCase().contains(_query) ||
          course.faculty.toLowerCase().contains(_query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    AppThemeScope.of(context);
    final selected = _selected;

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
      bottomNavigationBar: const AdBanner(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 24.0),
          children: [
            Text(
              'Choose the course you want to study. We will show you the '
              'UTME subject combinations, requirements and advice.',
              style: TextStyle(
                fontSize: 12.5, color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 12.0),
            _buildSearch(),
            const SizedBox(height: 12.0),
            if (selected != null) ...[
              _buildRequirements(selected),
              const SizedBox(height: 12.0),
              _buildAdvice(selected),
              const SizedBox(height: 20.0),
              Text(
                'Change course',
                style: TextStyle(
                    fontSize: 13.0,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary),
              ),
              const SizedBox(height: 8.0),
            ],
            ..._buildCourseTiles(),
            const SizedBox(height: 16.0),
            Text(
              'Indicative only — subject requirements change between years '
              'and schools. Always confirm the current official JAMB/UTME '
              'brochure and your chosen university before registering.',
              style: TextStyle(
                  fontSize: 10.5, color: AppColors.textMuted, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearch() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: AppColors.border),
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search a course, e.g. Medicine, Engineering, Law...',
          hintStyle: TextStyle(fontSize: 13.0, color: AppColors.textMuted),
          prefixIcon: const Icon(Icons.search_rounded,
              color: AppColors.primary, size: 20.0),
          suffixIcon: _query.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 18.0),
                  onPressed: _searchController.clear,
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12.0),
        ),
      ),
    );
  }

  List<Widget> _buildCourseTiles() {
    final courses = _filtered;
    if (courses.isEmpty) {
      return [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18.0),
          decoration: BoxDecoration(
            color: AppColors.glassBg,
            borderRadius: BorderRadius.circular(14.0),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Text(
            'No course matches "$_query". Try a shorter search.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
          ),
        ),
      ];
    }
    return [
      for (final course in courses)
        Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: _courseTile(course),
        ),
    ];
  }

  Widget _courseTile(CourseCombination course) {
    final isSelected = _selected?.id == course.id;
    return InkWell(
      borderRadius: BorderRadius.circular(13.0),
      onTap: () => setState(() => _selected = course),
      child: Container(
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
            Icon(
              isSelected ? Icons.check_circle_rounded : Icons.school_rounded,
              color: isSelected ? AppColors.primary : AppColors.textMuted,
              size: 18.0,
            ),
            const SizedBox(width: 10.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.course,
                    style: TextStyle(
                        fontSize: 13.0,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary),
                  ),
                  Text(
                    course.faculty,
                    style: TextStyle(fontSize: 10.5, color: AppColors.textMuted),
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

  Widget _buildRequirements(CourseCombination course) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.correctLight,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.correct.withOpacity(0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.correct, size: 22.0),
              const SizedBox(width: 10.0),
              Expanded(
                child: Text(
                  course.course,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15.0,
                      color: AppColors.correct),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4.0),
          Text(
            course.faculty,
            style:
                TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 14.0),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
            decoration: BoxDecoration(
              color: AppColors.surface.withOpacity(0.7),
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Row(
              children: [
                const Icon(Icons.book_rounded,
                    color: AppColors.primary, size: 17.0),
                const SizedBox(width: 8.0),
                Expanded(
                  child: Text(
                    'Use of English is compulsory for every UTME candidate.',
                    style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12.0),
          Text(
            'Accepted subject combination${course.combinations.length > 1 ? 's' : ''}',
            style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12.5,
                color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8.0),
          for (final combo in course.combinations)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.arrow_right_rounded,
                      color: AppColors.correct, size: 18.0),
                  const SizedBox(width: 4.0),
                  Expanded(
                    child: Text(
                      combo.join('  +  '),
                      style: TextStyle(
                          fontSize: 12.5,
                          height: 1.35,
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAdvice(CourseCombination course) {
    final required = <String>{};
    for (final combo in course.combinations) {
      required.addAll(combo);
    }
    required.remove(SubjectCombinationService.compulsorySubject);
    final scienceHeavy = required.contains('Physics') ||
        required.contains('Chemistry') ||
        required.contains('Biology');
    final mathsHeavy = required.contains('Mathematics');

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
          Row(
            children: [
              const Icon(Icons.lightbulb_rounded,
                  color: AppColors.accent, size: 20.0),
              const SizedBox(width: 8.0),
              Text(
                'Advice',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 10.0),
          _adviceLine(
            'Register Use of English plus these ${course.combinations.first.length - 1} subjects exactly as shown above.',
          ),
          if (scienceHeavy)
            _adviceLine(
              'This is a science-based course. Strengthen your foundation in the required science subjects before the UTME.',
            ),
          if (mathsHeavy)
            _adviceLine(
              'Mathematics is required. Practise it regularly — accuracy and speed both matter.',
            ),
          _adviceLine(
            'Check your university\'s current brochure: some courses also require specific O\'Level results or a Post-UTME screening.',
          ),
          _adviceLine(
            'Pick a combination you can score well in. A valid combination with strong grades is better than a difficult one you cannot manage.',
          ),
        ],
      ),
    );
  }

  Widget _adviceLine(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6.0, right: 8.0),
            child: CircleAvatar(radius: 3.0, backgroundColor: AppColors.primary),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                  fontSize: 12.0,
                  height: 1.4,
                  color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

