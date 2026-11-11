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
  /// Opens directly on this category (used by the Home "Past Questions" card).
  final MaterialCategory? initialCategory;

  const StudyMaterialsScreen({super.key, this.initialCategory});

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
    final initial = widget.initialCategory;
    if (initial != null) {
      _tabController.index = MaterialCategory.values.indexOf(initial);
    }
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim();
      });
    });
    // Refresh locked cards/premium badges right after an activation so the
    // library doesn't keep routing to the upgrade page.
    EntitlementService.instance.addListener(_onEntitlementChanged);
  }

  void _onEntitlementChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    EntitlementService.instance.removeListener(_onEntitlementChanged);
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
                // Tapping a tab while a search is active must show that
                // tab's list — otherwise the highlight moves but the body
                // keeps rendering search results.
                onTap: (_) {
                  if (_searchController.text.isNotEmpty) {
                    _searchController.clear();
                  }
                },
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
                  'Unlock All PDFs (₦1,000)',
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      fontSize: 13.0),
                ),
                Text(
                  'Study-note volumes, past-question papers & Post-UTME papers',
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

    return _buildGrid(results);
  }

  Widget _buildCategoryList(MaterialCategory category) {
    final list = StudyMaterialsService.instance.getByCategory(category);
    return _buildGrid(list);
  }

  Widget _buildGrid(List<StudyMaterial> items) {
    if (items.isEmpty) return _buildEmptyState();
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.0,
        mainAxisSpacing: 12.0,
        mainAxisExtent: 224.0,
      ),
      itemCount: items.length,
      itemBuilder: (context, idx) => _buildMaterialCard(context, items[idx]),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_stories_rounded,
                size: 52.0, color: AppColors.textMuted),
            const SizedBox(height: 14.0),
            Text(
              'No materials here yet',
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15.0,
                  color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6.0),
            Text(
              'Fresh volumes and past questions are on the way — check back soon.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 12.5, color: AppColors.textSecondary, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  int? _savedPage(StudyMaterial material) {
    if (!Hive.isBoxOpen(AppConstants.settingsBox)) return null;
    final value =
        Hive.box(AppConstants.settingsBox).get('material_page_${material.id}');
    return value is int && value > 1 ? value : null;
  }

  Color _categoryTint(MaterialCategory category) {
    switch (category) {
      case MaterialCategory.volume:
        return AppColors.primary;
      case MaterialCategory.pastQuestion:
        return AppColors.secondary;
      case MaterialCategory.postUtme:
        return AppColors.accent;
    }
  }

  IconData _categoryIcon(MaterialCategory category) {
    switch (category) {
      case MaterialCategory.volume:
        return Icons.auto_stories_rounded;
      case MaterialCategory.pastQuestion:
        return Icons.menu_book_rounded;
      case MaterialCategory.postUtme:
        return Icons.account_balance_rounded;
    }
  }

  Widget _buildMaterialCard(BuildContext context, StudyMaterial material) {
    final isPremium = EntitlementService.instance.isPremium;
    final isLocked = material.isPremiumOnly && !isPremium;
    final resumePage = _savedPage(material);
    final tint = _categoryTint(material.category);

    return GestureDetector(
      onTap: () {
        if (isLocked) {
          // Locked cards open the upgrade page directly.
          Navigator.pushNamed(context, AppRoutes.activation);
          return;
        }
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
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.glassBg,
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(
            color: isLocked ? AppColors.glassBorder : tint.withOpacity(0.35),
            width: 1.0,
          ),
        ),
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover art with lock overlay
            Container(
              height: 84.0,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    tint.withOpacity(0.18),
                    tint.withOpacity(0.06),
                  ],
                ),
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(color: tint.withOpacity(0.25)),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Icon(
                      _categoryIcon(material.category),
                      color: tint,
                      size: 36.0,
                    ),
                  ),
                  if (isLocked)
                    const Positioned(
                      top: 8.0,
                      right: 8.0,
                      child: Icon(Icons.lock_rounded,
                          size: 15.0, color: AppColors.accent),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8.0),

            // Badges (kept in a fixed band so titles line up across cards)
            SizedBox(
              height: 16.0,
              child: Row(
                children: [
                  if (material.hasNativeContent)
                    Container(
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
                  if (material.hasNativeContent && !material.isPremiumOnly)
                    const SizedBox(width: 6.0),
                  if (!material.isPremiumOnly)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6.0, vertical: 2.0),
                      decoration: BoxDecoration(
                        color: AppColors.correctLight,
                        borderRadius: BorderRadius.circular(6.0),
                      ),
                      child: const Text('FREE PREVIEW',
                          style: TextStyle(
                              color: AppColors.correct,
                              fontSize: 8.5,
                              fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4.0),

            // Title
            Text(
              material.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                  color: AppColors.textPrimary,
                  height: 1.2),
            ),
            const SizedBox(height: 3.0),

            // Subtitle
            Text(
              material.subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontSize: 10.5, color: AppColors.textSecondary, height: 1.3),
            ),
            const Spacer(),

            // Meta: size • tag • continue
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: material.fileSize,
                    style: TextStyle(
                        fontSize: 10.5,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w600),
                  ),
                  TextSpan(
                    text: '  •  ',
                    style:
                        TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                  ),
                  TextSpan(
                    text: material.tag,
                    style: TextStyle(
                        fontSize: 10.5,
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold),
                  ),
                  if (resumePage != null && resumePage > 1)
                    TextSpan(
                      text: '  •  Continue p. $resumePage',
                      style: const TextStyle(
                          fontSize: 10.5,
                          color: AppColors.correct,
                          fontWeight: FontWeight.bold),
                    ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
