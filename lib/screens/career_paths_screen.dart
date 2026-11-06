import 'package:flutter/material.dart';
import '../config/routes.dart';
import '../config/theme.dart';
import '../models/career_guide.dart';
import '../services/career_guides_service.dart';
import '../services/entitlement_service.dart';

/// Entry point for the Career Paths feature: browse the bundled faculty
/// guides or search all 70 courses and 240+ job roles.
class CareerPathsScreen extends StatefulWidget {
  const CareerPathsScreen({super.key});

  @override
  State<CareerPathsScreen> createState() => _CareerPathsScreenState();
}

class _CareerPathsScreenState extends State<CareerPathsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  List<FacultyGuide>? _faculties;

  @override
  void initState() {
    super.initState();
    EntitlementService.instance.addListener(_onEntitlementChanged);
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.trim());
    });
    CareerGuidesService.instance.load().then((guides) {
      if (mounted) setState(() => _faculties = guides);
    });
  }

  /// Premium is checked in [build], so activating while this screen sits
  /// behind the upgrade page must trigger a re-check.
  void _onEntitlementChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    EntitlementService.instance.removeListener(_onEntitlementChanged);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPremium = EntitlementService.instance.isPremium;
    final faculties = _faculties;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Career Paths',
          style:
              TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: !isPremium
            ? _buildLocked(context)
            : faculties == null
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primary))
                : Column(
                    children: [
                      // Search
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18.0, 6.0, 18.0, 0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14.0),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Search courses, careers, skills...',
                              hintStyle: TextStyle(
                                  fontSize: 13.0, color: AppColors.textMuted),
                              prefixIcon: const Icon(Icons.search_rounded,
                                  color: AppColors.primary, size: 20.0),
                              suffixIcon: _query.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, size: 18.0),
                                      onPressed: _searchController.clear,
                                    )
                                  : null,
                              border: InputBorder.none,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 12.0),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4.0),
                      Expanded(
                        child: _query.isNotEmpty
                            ? _buildSearchResults(faculties)
                            : _buildFacultyGrid(faculties),
                      ),
                    ],
                  ),
      ),
    );
  }

  /// Paywall shown in-place when a non-Premium user opens Career Paths
  /// (the Home card routes here only for Premium users; this guards any
  /// other entry point).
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
              'Career Paths is a Premium feature',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 20.0,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary),
            ),
            const SizedBox(height: 8.0),
            Text(
              'Browse all 10 faculty career guides: every course, what it '
              'leads to, entry requirements, skills and indicative salaries.',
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
                    // EntitlementService also notifies; this covers any
                    // path that grants premium without a notify.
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

  Widget _buildSearchResults(List<FacultyGuide> faculties) {
    final results = CareerGuidesService.search(faculties, _query);
    if (results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search_off_rounded,
                  size: 48.0, color: AppColors.textMuted),
              const SizedBox(height: 12.0),
              Text(
                'No careers matching "$_query"',
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final item = results[index];
        return _CourseTile(
          course: item.course,
          caption: item.faculty.faculty,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CourseDetailScreen(
                  faculty: item.faculty, course: item.course),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFacultyGrid(List<FacultyGuide> faculties) {
    if (faculties.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            'Career guide content is not available yet.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      children: [
        Text(
          'Pick a faculty to see the courses it offers, what each leads to, '
          'entry requirements and indicative salaries.',
          style: TextStyle(
              color: AppColors.textSecondary, fontSize: 13.0, height: 1.4),
        ),
        const SizedBox(height: 14.0),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12.0,
          crossAxisSpacing: 12.0,
          mainAxisExtent: 88.0,
          children: [
            for (final faculty in faculties)
              _FacultyCard(
                faculty: faculty,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FacultyScreen(faculty: faculty),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16.0),
        if (faculties.first.disclaimer.isNotEmpty)
          Text(
            faculties.first.disclaimer,
            style: TextStyle(
                color: AppColors.textMuted, fontSize: 10.5, height: 1.4),
          ),
        const SizedBox(height: 12.0),
      ],
    );
  }
}

IconData _facultyIcon(String id) {
  if (id.contains('health')) return Icons.medical_services_rounded;
  if (id.contains('law')) return Icons.gavel_rounded;
  if (id.contains('engineering')) return Icons.precision_manufacturing_rounded;
  if (id.contains('computing')) return Icons.computer_rounded;
  if (id.contains('science')) return Icons.science_rounded;
  if (id.contains('management')) return Icons.account_balance_rounded;
  if (id.contains('social')) return Icons.groups_rounded;
  if (id.contains('arts')) return Icons.palette_rounded;
  if (id.contains('education')) return Icons.school_rounded;
  if (id.contains('agriculture')) return Icons.grass_rounded;
  return Icons.work_outline_rounded;
}

const List<Color> _facultyTints = [
  AppColors.primary,
  AppColors.secondary,
  AppColors.xp,
  AppColors.accent,
];

class _FacultyCard extends StatelessWidget {
  final FacultyGuide faculty;
  final VoidCallback onTap;

  const _FacultyCard({required this.faculty, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tint = _facultyTints[
        (faculty.id.hashCode & 0x7fffffff) % _facultyTints.length];

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: tint.withOpacity(0.08),
          borderRadius: BorderRadius.circular(18.0),
          border: Border.all(color: tint.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: tint.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(_facultyIcon(faculty.id), color: tint, size: 20.0),
            ),
            const SizedBox(width: 10.0),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    faculty.faculty.replaceFirst('Faculty of ', ''),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 13.0,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        height: 1.2),
                  ),
                  const SizedBox(height: 3.0),
                  Text(
                    '${faculty.courses.length} courses · ${faculty.roleCount} careers',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 10.0,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CourseTile extends StatelessWidget {
  final CourseGuide course;
  final String? caption;
  final VoidCallback onTap;

  const _CourseTile({required this.course, this.caption, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10.0),
      decoration: BoxDecoration(
        color: AppColors.glassBg,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
        leading: Container(
          width: 42.0,
          height: 42.0,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: const Icon(Icons.school_rounded,
              color: AppColors.primary, size: 20.0),
        ),
        title: Text(
          course.course,
          style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14.0,
              color: AppColors.textPrimary),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2.0),
            Text(
              [
                if (caption != null) caption!,
                if (course.durationYears > 0) '${course.durationYears} years',
                '${course.careerPaths.length} careers',
              ].join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.0, color: AppColors.textSecondary),
            ),
          ],
        ),
        trailing: Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
      ),
    );
  }
}

/// One faculty guide: intro, its courses, and the pre-application notes.
class FacultyScreen extends StatelessWidget {
  final FacultyGuide faculty;

  const FacultyScreen({super.key, required this.faculty});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          faculty.faculty,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16.0,
              color: AppColors.primary),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          children: [
            if (faculty.intro.isNotEmpty)
              _SectionCard(title: 'Overview', child: Text(faculty.intro)),
            _SectionCard(
              title: 'Programmes (${faculty.courses.length})',
              child: Column(
                children: [
                  for (final course in faculty.courses)
                    _CourseTile(
                      course: course,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CourseDetailScreen(
                              faculty: faculty, course: course),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (faculty.generalEntryRequirements.isNotEmpty)
              _SectionCard(
                title: 'Before you apply',
                child: Text(faculty.generalEntryRequirements),
              ),
            if (faculty.generalAdvice.isNotEmpty)
              _SectionCard(
                title: 'General advice',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final tip in faculty.generalAdvice)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 6.0),
                              child: Icon(Icons.check_circle_rounded,
                                  color: AppColors.primary, size: 13.0),
                            ),
                            const SizedBox(width: 8.0),
                            Expanded(
                              child: Text(tip,
                                  style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12.5,
                                      height: 1.4)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            if (faculty.nationalService.isNotEmpty)
              _SectionCard(
                title: 'After graduation',
                child: Text(faculty.nationalService),
              ),
            if (faculty.salaryNote.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4.0, bottom: 16.0),
                child: Text(
                  faculty.salaryNote,
                  style: TextStyle(
                      color: AppColors.textMuted, fontSize: 10.5, height: 1.4),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Full detail for one degree programme and the careers it leads to.
class CourseDetailScreen extends StatelessWidget {
  final FacultyGuide faculty;
  final CourseGuide course;

  const CourseDetailScreen(
      {super.key, required this.faculty, required this.course});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Course Guide',
          style:
              TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18.0),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(20.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.course,
                    style: const TextStyle(
                        color: AppColors.onPrimary,
                        fontSize: 20.0,
                        fontWeight: FontWeight.w800,
                        height: 1.2),
                  ),
                  const SizedBox(height: 8.0),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 6.0,
                    children: [
                      _Chip(label: course.department),
                      if (course.durationYears > 0)
                        _Chip(label: '${course.durationYears} years'),
                      _Chip(label: '${course.careerPaths.length} careers'),
                    ],
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    faculty.faculty,
                    style: TextStyle(
                        color: AppColors.onPrimary.withOpacity(0.8),
                        fontSize: 11.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14.0),
            if (course.overview.isNotEmpty)
              _SectionCard(
                  title: 'What you will study', child: Text(course.overview)),
            if (course.entryRequirements.isNotEmpty)
              _SectionCard(
                  title: 'Entry requirements',
                  child: Text(course.entryRequirements)),
            if (course.careerPaths.isNotEmpty)
              _SectionCard(
                title: 'Where it takes you',
                child: Column(
                  children: [
                    for (final role in course.careerPaths)
                      _RoleCard(role: role),
                  ],
                ),
              ),
            if (course.skills.isNotEmpty)
              _SectionCard(
                title: 'Skills you will build',
                child: Wrap(
                  spacing: 8.0,
                  runSpacing: 8.0,
                  children: [
                    for (final skill in course.skills)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10.0, vertical: 6.0),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10.0),
                          border: Border.all(
                              color: AppColors.primary.withOpacity(0.25)),
                        ),
                        child: Text(skill,
                            style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600)),
                      ),
                  ],
                ),
              ),
            if (course.furtherStudy.isNotEmpty)
              _SectionCard(
                  title: 'Further study', child: Text(course.furtherStudy)),
            if (course.advice.isNotEmpty)
              _SectionCard(
                title: 'Advice',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final tip in course.advice)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 6.0),
                              child: Icon(Icons.tips_and_updates_rounded,
                                  color: AppColors.accent, size: 14.0),
                            ),
                            const SizedBox(width: 8.0),
                            Expanded(
                              child: Text(tip,
                                  style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12.5,
                                      height: 1.4)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            if (faculty.disclaimer.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4.0, bottom: 20.0),
                child: Text(
                  faculty.disclaimer,
                  style: TextStyle(
                      color: AppColors.textMuted, fontSize: 10.5, height: 1.4),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final CareerRole role;

  const _RoleCard({required this.role});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            role.title,
            style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14.0,
                color: AppColors.textPrimary),
          ),
          if (role.notes.isNotEmpty) ...[
            const SizedBox(height: 5.0),
            Text(role.notes,
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.0,
                    height: 1.4)),
          ],
          if (role.sectors.isNotEmpty) ...[
            const SizedBox(height: 8.0),
            Wrap(
              spacing: 6.0,
              runSpacing: 6.0,
              children: [
                for (final sector in role.sectors)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8.0, vertical: 4.0),
                    decoration: BoxDecoration(
                      color: AppColors.xpLight.withOpacity(0.35),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(sector,
                        style: TextStyle(
                            fontSize: 10.5,
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600)),
                  ),
              ],
            ),
          ],
          if (role.hasSalary) ...[
            const SizedBox(height: 8.0),
            Row(
              children: [
                const Icon(Icons.payments_rounded,
                    size: 14.0, color: AppColors.correct),
                const SizedBox(width: 6.0),
                Expanded(
                  child: Text(
                    [
                      if (role.salaryEntry.isNotEmpty)
                        'Entry ${role.salaryEntry}',
                      if (role.salaryExperienced.isNotEmpty)
                        'Experienced ${role.salaryExperienced}',
                    ].join('  ·  '),
                    style: TextStyle(
                        fontSize: 11.0,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ],
          if (role.requirements.isNotEmpty) ...[
            const SizedBox(height: 6.0),
            Text(
              role.requirements,
              style: TextStyle(
                  color: AppColors.textMuted, fontSize: 11.0, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;

  const _Chip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: AppColors.onPrimary.withOpacity(0.2),
        borderRadius: BorderRadius.circular(9.0),
      ),
      child: Text(
        label,
        style: const TextStyle(
            color: AppColors.onPrimary,
            fontSize: 11.0,
            fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14.0),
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
          const SizedBox(height: 10.0),
          DefaultTextStyle.merge(
            style: TextStyle(
                color: AppColors.textSecondary, fontSize: 12.5, height: 1.5),
            child: child,
          ),
        ],
      ),
    );
  }
}
