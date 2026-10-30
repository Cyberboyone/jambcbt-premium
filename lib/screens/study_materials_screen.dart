import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../config/theme.dart';
import '../config/constants.dart';
import '../config/routes.dart';
import '../models/study_material.dart';
import '../services/study_materials_service.dart';
import '../services/entitlement_service.dart';
import 'pdf_viewer_screen.dart';
import 'material_reader_screen.dart';

class StudyMaterialsScreen extends StatefulWidget {
  const StudyMaterialsScreen({super.key});

  @override
  State<StudyMaterialsScreen> createState() => _StudyMaterialsScreenState();
}

class _StudyMaterialsScreenState extends State<StudyMaterialsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim();
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    AppThemeScope.of(context);
    final isPremium = EntitlementService.instance.isPremium;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Study Library & PDFs',
          style:
              TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              isPremium
                  ? Icons.verified_rounded
                  : Icons.workspace_premium_rounded,
              color: isPremium ? AppColors.correct : AppColors.accent,
            ),
            tooltip: isPremium ? 'Premium Active' : 'Activate Premium',
            onPressed: () => Navigator.pushNamed(context, AppRoutes.activation),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(104.0),
          child: Column(
            children: [
              // Search Field
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14.0),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search volumes, past questions, university...',
                      hintStyle:
                          TextStyle(fontSize: 13.0, color: AppColors.textMuted),
                      prefixIcon: const Icon(Icons.search_rounded,
                          color: AppColors.primary, size: 20.0),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18.0),
                              onPressed: () => _searchController.clear(),
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 12.0),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10.0),

              // Tabs
              TabBar(
                controller: _tabController,
                indicatorColor: AppColors.primary,
                indicatorWeight: 3.0,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textMuted,
                labelStyle: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 13.0),
                unselectedLabelStyle: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 13.0),
                tabs: const [
                  Tab(text: 'JAMB Volumes'),
                  Tab(text: 'Past Questions'),
                  Tab(text: 'Post-UTME'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (!isPremium) _buildUpgradeNotice(context),
            Expanded(
              child: _searchQuery.isNotEmpty
                  ? _buildSearchResults()
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _buildCategoryList(MaterialCategory.volume),
                        _buildCategoryList(MaterialCategory.pastQuestion),
                        _buildCategoryList(MaterialCategory.postUtme),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpgradeNotice(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16.0, 10.0, 16.0, 4.0),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: AppColors.accent.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14.0),
        border: Border.all(color: AppColors.accent.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_clock_rounded,
              color: AppColors.accent, size: 24.0),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Unlock All 40+ PDFs (₦1,000)',
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      fontSize: 13.0),
                ),
                Text(
                  'Syllabus volumes, past question books & Post-UTME papers',
                  style:
                      TextStyle(fontSize: 11.0, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.activation),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              padding:
                  const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0)),
            ),
            child: const Text('Unlock',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.0)),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    final results = StudyMaterialsService.instance.search(_searchQuery);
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
                'No materials matching "$_searchQuery"',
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
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      itemCount: results.length,
      itemBuilder: (context, idx) => _buildMaterialTile(context, results[idx]),
    );
  }

  Widget _buildCategoryList(MaterialCategory category) {
    final list = StudyMaterialsService.instance.getByCategory(category);
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      itemCount: list.length,
      itemBuilder: (context, idx) => _buildMaterialTile(context, list[idx]),
    );
  }

  int? _savedPage(StudyMaterial material) {
    if (!Hive.isBoxOpen(AppConstants.settingsBox)) return null;
    final value =
        Hive.box(AppConstants.settingsBox).get('material_page_${material.id}');
    return value is int && value > 1 ? value : null;
  }

  Widget _buildMaterialTile(BuildContext context, StudyMaterial material) {
    final isPremium = EntitlementService.instance.isPremium;
    final isLocked = material.isPremiumOnly && !isPremium;
    final resumePage = _savedPage(material);

    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      decoration: BoxDecoration(
        color: AppColors.glassBg,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(
          color: isLocked
              ? AppColors.glassBorder
              : AppColors.primary.withOpacity(0.3),
        ),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
        leading: Container(
          width: 44.0,
          height: 44.0,
          decoration: BoxDecoration(
            color: isLocked
                ? AppColors.accent.withOpacity(0.12)
                : AppColors.primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12.0),
          ),
          alignment: Alignment.center,
          child: Icon(
            material.category == MaterialCategory.postUtme
                ? Icons.account_balance_rounded
                : (material.category == MaterialCategory.volume
                    ? Icons.auto_stories_rounded
                    : Icons.menu_book_rounded),
            color: isLocked ? AppColors.accent : AppColors.primary,
            size: 22.0,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                material.title,
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.0,
                    color: AppColors.textPrimary),
              ),
            ),
            if (material.hasNativeContent)
              Container(
                margin: const EdgeInsets.only(left: 6.0),
                padding: const EdgeInsets.symmetric(
                    horizontal: 6.0, vertical: 2.0),
                decoration: BoxDecoration(
                  color: AppColors.correctLight,
                  borderRadius: BorderRadius.circular(6.0),
                ),
                child: const Text('READER',
                    style: TextStyle(
                        color: AppColors.correct,
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold)),
              ),
            if (!material.isPremiumOnly)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                decoration: BoxDecoration(
                  color: AppColors.correctLight,
                  borderRadius: BorderRadius.circular(6.0),
                ),
                child: const Text('FREE PREVIEW',
                    style: TextStyle(
                        color: AppColors.correct,
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold)),
              )
            else if (isLocked)
              const Icon(Icons.lock_rounded,
                  size: 16.0, color: AppColors.accent),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 3.0),
            Text(
              material.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 11.5, color: AppColors.textSecondary, height: 1.3),
            ),
            const SizedBox(height: 6.0),
            Row(
              children: [
                Text(
                  material.fileSize,
                  style: TextStyle(
                      fontSize: 10.5,
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 8.0),
                Text('•', style: TextStyle(color: AppColors.textMuted)),
                const SizedBox(width: 8.0),
                Text(
                  material.tag,
                  style: TextStyle(
                      fontSize: 10.5,
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold),
                ),
                if (resumePage != null && resumePage > 1) ...[
                  const SizedBox(width: 8.0),
                  Text('•', style: TextStyle(color: AppColors.textMuted)),
                  const SizedBox(width: 8.0),
                  Text(
                    'Continue p. $resumePage',
                    style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.correct,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ],
            ),
          ],
        ),
        trailing: Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        onTap: () {
          final route = material.hasNativeContent
              ? MaterialPageRoute(
                  builder: (_) => MaterialReaderScreen(material: material),
                )
              : MaterialPageRoute(
                  builder: (_) => PdfViewerScreen(material: material),
                );
          Navigator.push(context, route).then((_) {
            // Refresh so the "Continue p. N" hint reflects the new position.
            if (mounted) setState(() {});
          });
        },
      ),
    );
  }
}
