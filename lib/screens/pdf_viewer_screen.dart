import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:printing/printing.dart';
import '../config/constants.dart';
import '../config/theme.dart';
import '../models/study_material.dart';
import '../services/entitlement_service.dart';
import '../widgets/material_locked_gate.dart';

/// In-app reader for bundled PDF materials.
///
/// Uses pdfrx (PDFium) instead of the `printing` print-preview: continuous
/// scrolling, pinch-zoom, text selection/search and last-page resume.
class PdfViewerScreen extends StatefulWidget {
  final StudyMaterial material;

  const PdfViewerScreen({
    super.key,
    required this.material,
  });

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  final PdfViewerController _controller = PdfViewerController();

  /// Created only once the viewer reports ready. [PdfTextSearcher]'s
  /// constructor immediately subscribes to `controller.document`, which is
  /// null until pdfrx attaches the document — constructing it earlier
  /// throws a null-check error and the framework replaces the whole
  /// screen with a grey error view.
  PdfTextSearcher? _searcher;

  final TextEditingController _searchController = TextEditingController();

  int _currentPage = 1;
  int _pageCount = 0;
  int _initialPage = 1;
  bool _searchOpen = false;

  /// pdfrx compares viewer params by identity, so these must be stable across
  /// builds — otherwise every rebuild (e.g. each page change) forces a
  /// full re-layout. The callback delegates to the (possibly not yet
  /// created) searcher so the list identity never changes.
  late final List<PdfViewerPagePaintCallback> _pagePaintCallbacks = [
    _paintSearchMatches,
  ];

  void _paintSearchMatches(Canvas canvas, Rect pageRect, PdfPage page) {
    _searcher?.pageTextMatchPaintCallback(canvas, pageRect, page);
  }

  /// Builds the searcher on first use, once the controller is attached.
  PdfTextSearcher? _ensureSearcher() {
    if (_searcher == null && _controller.isReady) {
      final searcher = PdfTextSearcher(_controller);
      searcher.addListener(_onSearchChanged);
      _searcher = searcher;
    }
    return _searcher;
  }

  StudyMaterial get material => widget.material;

  String get _resumeKey => 'material_page_${material.id}';

  @override
  void initState() {
    super.initState();
    _initialPage = _readLastPage();
    _currentPage = _initialPage;
    EntitlementService.instance.addListener(_onEntitlementChanged);
  }

  @override
  void dispose() {
    EntitlementService.instance.removeListener(_onEntitlementChanged);
    _saveLastPage(_currentPage);
    _searcher?.removeListener(_onSearchChanged);
    _searcher?.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onEntitlementChanged() {
    if (mounted) setState(() {});
  }

  // --- Resume support -------------------------------------------------------

  int _readLastPage() {
    if (!Hive.isBoxOpen(AppConstants.settingsBox)) return 1;
    final value = Hive.box(AppConstants.settingsBox).get(_resumeKey);
    if (value is int && value > 0) return value;
    return 1;
  }

  void _saveLastPage(int page) {
    if (page < 1 || !Hive.isBoxOpen(AppConstants.settingsBox)) return;
    Hive.box(AppConstants.settingsBox).put(_resumeKey, page);
  }

  void _onSearchChanged() {
    if (mounted) setState(() {});
  }

  void _onPageChanged(int? pageNumber) {
    if (pageNumber == null || pageNumber == _currentPage) return;
    setState(() => _currentPage = pageNumber);
    _saveLastPage(pageNumber);
  }

  // --- Actions --------------------------------------------------------------

  void _toggleSearch() {
    setState(() {
      _searchOpen = !_searchOpen;
      if (!_searchOpen) {
        _searchController.clear();
        _searcher?.resetTextSearch();
      } else {
        _ensureSearcher();
      }
    });
  }

  void _runSearch(String value) {
    final pattern = value.trim();
    final searcher = _ensureSearcher();
    if (pattern.length < 2 || searcher == null || !_controller.isReady) {
      searcher?.resetTextSearch();
      setState(() {});
      return;
    }
    searcher.startTextSearch(pattern, caseInsensitive: true);
    setState(() {});
  }

  Future<void> _jumpToPage() async {
    if (_pageCount <= 0) return;
    final controller = TextEditingController(text: '$_currentPage');
    final result = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(
          'Jump to page',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: '1 – $_pageCount',
            hintStyle: TextStyle(color: AppColors.textMuted),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
              borderSide: BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
          ),
          onSubmitted: (value) {
            Navigator.pop(dialogContext, int.tryParse(value));
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(
              dialogContext,
              int.tryParse(controller.text),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Go'),
          ),
        ],
      ),
    );

    if (!mounted || result == null) return;
    final target = result.clamp(1, _pageCount);
    await _controller.goToPage(pageNumber: target);
  }

  Future<void> _sharePdf() async {
    try {
      final data = await rootBundle.load(material.assetPath);
      await Printing.sharePdf(
        bytes: data.buffer.asUint8List(),
        filename: '${material.title.replaceAll(' ', '_')}.pdf',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not export this document: $e')),
      );
    }
  }

  // --- Build ----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    AppThemeScope.of(context);
    final isPremium = EntitlementService.instance.isPremium;
    final isLocked = material.isPremiumOnly && !isPremium;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              material.title,
              style:
                  const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.0),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (!isLocked && _pageCount > 0)
              Text(
                'Page $_currentPage of $_pageCount',
                style: TextStyle(
                  fontSize: 11.0,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
          ],
        ),
        backgroundColor: AppColors.surface,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.primary),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (!isLocked) ...[
            IconButton(
              tooltip: 'Search in document',
              icon: Icon(
                Icons.search_rounded,
                color:
                    _searchOpen ? AppColors.primary : AppColors.textSecondary,
              ),
              onPressed: _toggleSearch,
            ),
            IconButton(
              tooltip: 'Jump to page',
              icon:
                  Icon(Icons.menu_book_rounded, color: AppColors.textSecondary),
              onPressed: _jumpToPage,
            ),
            if (!material.isPremiumOnly)
              IconButton(
                tooltip: 'Share',
                icon: Icon(Icons.ios_share_rounded,
                    color: AppColors.textSecondary),
                onPressed: _sharePdf,
              ),
            const SizedBox(width: 4.0),
          ],
          Container(
            margin: const EdgeInsets.only(right: 14.0),
            padding:
                const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
            decoration: BoxDecoration(
              color: isLocked
                  ? AppColors.accent.withOpacity(0.15)
                  : AppColors.correctLight,
              borderRadius: BorderRadius.circular(8.0),
            ),
            alignment: Alignment.center,
            child: Text(
              isLocked ? 'PREMIUM' : 'OFFLINE SECURE',
              style: TextStyle(
                color: isLocked ? AppColors.accent : AppColors.correct,
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: isLocked
          ? MaterialLockedGate(material: material)
          : Stack(
              children: [
                _buildPdfReader(),
                // Floating page pill, like the Naija Course reader.
                if (_pageCount > 0)
                  Positioned(
                    right: 14.0,
                    bottom: 14.0,
                    child: SafeArea(
                      top: false,
                      right: false,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14.0, vertical: 6.0),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.75),
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                        child: Text(
                          'Page $_currentPage / $_pageCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (_searchOpen)
                  Positioned(
                    top: 8.0,
                    left: 12.0,
                    right: 12.0,
                    child: _buildSearchBar(),
                  ),
              ],
            ),
    );
  }

  Widget _buildPdfReader() {
    return PdfViewer.asset(
      material.assetPath,
      controller: _controller,
      initialPageNumber: _initialPage,
      params: PdfViewerParams(
        backgroundColor: AppColors.background,
        margin: 6.0,
        maxScale: 8.0,
        panAxis: PanAxis.free,
        pageAnchor: PdfPageAnchor.top,
        pageDropShadow: const BoxShadow(
          color: Color(0x33000000),
          blurRadius: 6.0,
          spreadRadius: 1.0,
          offset: Offset(0, 2),
        ),
        textSelectionParams: const PdfTextSelectionParams(enabled: true),
        pagePaintCallbacks: _pagePaintCallbacks,
        onPageChanged: _onPageChanged,
        onViewerReady: _onViewerReady,
        loadingBannerBuilder: _buildLoadingBanner,
        errorBannerBuilder: _buildErrorBanner,
      ),
    );
  }

  void _onViewerReady(PdfDocument document, PdfViewerController controller) {
    if (!mounted) return;
    // The controller is attached now — safe to build the text searcher.
    final searcher = _ensureSearcher();
    // Run a query typed before the document finished loading.
    if (searcher != null && _searchOpen) {
      final pending = _searchController.text.trim();
      if (pending.length >= 2) {
        searcher.startTextSearch(pending, caseInsensitive: true);
      }
    }
    final count = document.pages.length;
    setState(() => _pageCount = count);
    // Guard against a stale saved page from a replaced/updated PDF.
    final safePage = _initialPage.clamp(1, count);
    if (safePage != _initialPage) {
      _initialPage = safePage;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) controller.goToPage(pageNumber: safePage);
      });
    }
  }

  Widget _buildLoadingBanner(
    BuildContext context,
    int bytesDownloaded,
    int? totalBytes,
  ) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 16.0),
          Text(
            'Opening document offline...',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(
    BuildContext context,
    Object error,
    StackTrace? stackTrace,
    PdfDocumentRef documentRef,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                color: AppColors.destructive, size: 48.0),
            const SizedBox(height: 12.0),
            Text(
              'Failed to open document',
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 6.0),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.0, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    final searcher = _ensureSearcher();
    final matches = searcher?.matches.length ?? 0;
    final current = (searcher?.currentIndex ?? -1) + 1;
    final isSearching = searcher?.isSearching ?? false;
    final statusText = isSearching
        ? 'Searching…'
        : (matches == 0 ? 'No matches' : '$current of $matches');

    return Material(
      elevation: 6.0,
      borderRadius: BorderRadius.circular(14.0),
      color: AppColors.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                autofocus: true,
                textInputAction: TextInputAction.search,
                style: TextStyle(fontSize: 14.0, color: AppColors.textPrimary),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: 'Search this document',
                  hintStyle: TextStyle(color: AppColors.textMuted),
                  prefixIcon: const Icon(Icons.search_rounded,
                      size: 20.0, color: AppColors.primary),
                  prefixIconConstraints:
                      const BoxConstraints(minWidth: 34.0, minHeight: 34.0),
                ),
                onChanged: _runSearch,
                onSubmitted: _runSearch,
              ),
            ),
            const SizedBox(width: 6.0),
            Text(
              statusText,
              style: TextStyle(
                fontSize: 11.0,
                fontWeight: FontWeight.w600,
                color: matches == 0 && !isSearching
                    ? AppColors.textMuted
                    : AppColors.textSecondary,
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.keyboard_arrow_up_rounded, size: 22.0),
              color: AppColors.textSecondary,
              onPressed: matches > 0 ? () => searcher?.goToPrevMatch() : null,
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 22.0),
              color: AppColors.textSecondary,
              onPressed: matches > 0 ? () => searcher?.goToNextMatch() : null,
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close_rounded, size: 20.0),
              color: AppColors.textMuted,
              onPressed: _toggleSearch,
            ),
          ],
        ),
      ),
    );
  }
}
