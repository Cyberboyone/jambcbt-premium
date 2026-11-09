import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../config/constants.dart';
import '../config/theme.dart';
import '../models/study_content.dart';
import '../models/study_material.dart';
import '../services/entitlement_service.dart';
import '../widgets/material_locked_gate.dart';

/// Reading surface for materials that ship as structured content instead of
/// PDFs (`assets/materials/content/*.json`).
class MaterialReaderScreen extends StatefulWidget {
  final StudyMaterial material;

  const MaterialReaderScreen({
    super.key,
    required this.material,
  });

  @override
  State<MaterialReaderScreen> createState() => _MaterialReaderScreenState();
}

enum ReaderTheme { app, dark, sepia }

class _Palette {
  final Color background;
  final Color page;
  final Color text;
  final Color muted;
  final Color accent;
  final Color divider;

  const _Palette({
    required this.background,
    required this.page,
    required this.text,
    required this.muted,
    required this.accent,
    required this.divider,
  });
}

class _MaterialReaderScreenState extends State<MaterialReaderScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  Future<StudyContent>? _future;
  StudyContent? _content;

  /// Hive keys, shared with the PDF viewer so resume works either way.
  String get _resumeKey => 'material_page_${material.id}';

  StudyMaterial get material => widget.material;

  int _initialPage = 1;
  int _currentPage = 1;
  bool _restored = false;

  int _fontSize = 17;
  double _lineHeight = 1.65;
  ReaderTheme _theme = ReaderTheme.app;

  bool _searchOpen = false;
  String _query = '';
  List<ContentMatch> _matches = const [];
  int _matchIndex = 0;
  Timer? _searchDebounce;

  /// Measured page heights, keyed by page index. Used to turn a page number
  /// into a scroll offset in a lazily built list.
  final Map<int, double> _measuredHeights = {};
  int? _pendingPage;
  int? _pendingBlock;
  GlobalKey _targetKey = GlobalKey(debugLabel: 'reader-target');
  int _layoutVersion = 0;

  @override
  void initState() {
    super.initState();
    _initialPage = _readSavedPage();
    _currentPage = _initialPage;
    _loadPreferences();
    // Swap the paywall for the content as soon as an activation succeeds.
    EntitlementService.instance.addListener(_onEntitlementChanged);
    final contentPath = material.contentPath;
    if (contentPath == null) {
      _future = Future.error(
        StateError('No reading content bundled for "${material.id}"'),
      );
    } else {
      _future = StudyContent.loadFromAsset(contentPath).then((content) {
        _content = content;
        return content;
      });
    }
  }

  @override
  void dispose() {
    EntitlementService.instance.removeListener(_onEntitlementChanged);
    _savePage(_currentPage);
    _searchDebounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onEntitlementChanged() {
    if (mounted) setState(() {});
  }

  // --- Persistence ----------------------------------------------------------

  int _readSavedPage() {
    if (!Hive.isBoxOpen(AppConstants.settingsBox)) return 1;
    final value = Hive.box(AppConstants.settingsBox).get(_resumeKey);
    return value is int && value > 0 ? value : 1;
  }

  void _savePage(int page) {
    if (page < 1 || !Hive.isBoxOpen(AppConstants.settingsBox)) return;
    Hive.box(AppConstants.settingsBox).put(_resumeKey, page);
  }

  void _loadPreferences() {
    if (!Hive.isBoxOpen(AppConstants.settingsBox)) return;
    final box = Hive.box(AppConstants.settingsBox);
    final font = box.get('reader_font_size');
    final spacing = box.get('reader_line_height');
    final theme = box.get('reader_theme');
    if (font is int && font >= 12 && font <= 30) _fontSize = font;
    if (spacing is double && spacing >= 1.2 && spacing <= 2.4) {
      _lineHeight = spacing;
    }
    if (theme is String) {
      for (final value in ReaderTheme.values) {
        if (value.name == theme) _theme = value;
      }
    }
  }

  void _savePreferences() {
    if (!Hive.isBoxOpen(AppConstants.settingsBox)) return;
    final box = Hive.box(AppConstants.settingsBox);
    box.put('reader_font_size', _fontSize);
    box.put('reader_line_height', _lineHeight);
    box.put('reader_theme', _theme.name);
  }

  // --- Palette --------------------------------------------------------------

  _Palette get _palette {
    switch (_theme) {
      case ReaderTheme.dark:
        return const _Palette(
          background: Color(0xFF0A1628),
          page: Color(0xFF101C33),
          text: Color(0xFFE6ECF5),
          muted: Color(0xFF7E92B5),
          accent: Color(0xFF33C17E),
          divider: Color(0xFF1E3060),
        );
      case ReaderTheme.sepia:
        return const _Palette(
          background: Color(0xFFEDE3D2),
          page: Color(0xFFFAF4E7),
          text: Color(0xFF3B3226),
          muted: Color(0xFF8A7C63),
          accent: Color(0xFF007A40),
          divider: Color(0xFFD9CDB6),
        );
      case ReaderTheme.app:
        return _Palette(
          background: AppColors.background,
          page: AppColors.surface,
          text: AppColors.textPrimary,
          muted: AppColors.textSecondary,
          accent: AppColors.primary,
          divider: AppColors.border,
        );
    }
  }

  // --- Layout maths ---------------------------------------------------------

  /// Rough height of a page before it has been measured.
  double _estimateHeight(int index) {
    final content = _content;
    if (content == null || index >= content.pages.length) return 400.0;
    final chars = content.pages[index].characterCount;
    final width = MediaQuery.sizeOf(context).width - 36.0;
    final charsPerLine = (width / (_fontSize * 0.5)).clamp(20, 200);
    final lines = (chars / charsPerLine).ceil() + 1;
    return lines * _fontSize * _lineHeight + 48.0;
  }

  double _sumHeightsUpTo(int index) {
    var offset = 8.0; // ListView top padding
    for (var i = 0; i < index; i++) {
      offset += _measuredHeights[i] ?? _estimateHeight(i);
    }
    return offset;
  }

  /// Offset estimate corrected against the scrollable's own view of the total
  /// content height, which fixes a systematic over/under-estimate.
  double _scaledOffset(int index) {
    final content = _content;
    final raw = _sumHeightsUpTo(index);
    if (content == null || _measuredHeights.length < 8) return raw;

    final position =
        _scrollController.hasClients ? _scrollController.position : null;
    if (position == null) return raw;

    final estimatedTotal = _sumHeightsUpTo(content.pages.length);
    final actualTotal = position.maxScrollExtent + position.viewportDimension;
    if (estimatedTotal <= 0 || actualTotal <= 0) return raw;

    final scale = (actualTotal / estimatedTotal).clamp(0.4, 2.5);
    return raw * scale;
  }

  int _pageAtOffset(double offset) {
    final content = _content;
    if (content == null) return 1;
    var cursor = 8.0;
    for (var i = 0; i < content.pages.length; i++) {
      cursor += _measuredHeights[i] ?? _estimateHeight(i);
      if (offset < cursor) return i + 1;
    }
    return content.pages.length;
  }

  void _onPageMeasured(int index, double height) {
    final previous = _measuredHeights[index];
    if (previous != null && (previous - height).abs() < 0.5) return;
    _measuredHeights[index] = height;
  }

  bool get _hasPendingTarget => _pendingPage != null;

  /// Reveals the pending page/block.
  ///
  /// Pages are built lazily, so the first offset is only an estimate. The
  /// estimate is corrected against the scrollable's own total, then swept by
  /// viewport-sized steps until the target widget exists and can be scrolled
  /// into view. Jumps are instant so a failed attempt is not visible as a
  /// flicker; only the final reveal animates.
  Future<void> _revealTarget({required bool animate}) async {
    if (!_hasPendingTarget || !mounted) return;

    final pageIndex = _pendingPage!;
    final viewport = _scrollController.hasClients
        ? _scrollController.position.viewportDimension
        : 600.0;
    final offsets = <double>[_scaledOffset(pageIndex)];

    // Sweep the neighbourhood of the estimate in case it was off.
    for (var step = 1; step <= 3; step++) {
      offsets.add(offsets.first - viewport * step * 0.9);
      offsets.add(offsets.first + viewport * step * 0.9);
    }

    for (final raw in offsets) {
      if (!mounted || !_scrollController.hasClients || !_hasPendingTarget) {
        break;
      }
      final position = _scrollController.position;
      final target = raw.clamp(0.0, position.maxScrollExtent.toDouble());
      _scrollController.jumpTo(target);
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) break;

      final targetContext = _targetKey.currentContext;
      if (targetContext != null) {
        await Scrollable.ensureVisible(
          targetContext,
          duration: animate ? const Duration(milliseconds: 240) : Duration.zero,
          curve: Curves.easeOutCubic,
          alignment: 0.0,
        );
        break;
      }
    }

    if (!mounted) return;
    setState(() {
      _pendingPage = null;
      _pendingBlock = null;
    });
  }

  Future<void> _jumpToPage(int page, {bool animate = true}) async {
    final content = _content;
    if (content == null || content.pages.isEmpty) return;
    final index = page.clamp(1, content.pages.length) - 1;
    setState(() {
      _pendingPage = index;
      _pendingBlock = null;
      _targetKey = GlobalKey(debugLabel: 'reader-page-$index');
    });
    await _revealTarget(animate: animate);
  }

  Future<void> _jumpToMatch(ContentMatch match) async {
    final content = _content;
    if (content == null) return;
    setState(() {
      _pendingPage = match.pageIndex;
      _pendingBlock = match.blockIndex;
      _targetKey = GlobalKey(debugLabel: 'reader-match');
    });
    await _revealTarget(animate: true);
  }

  // --- Search ---------------------------------------------------------------

  void _toggleSearch() {
    _searchDebounce?.cancel();
    setState(() {
      _searchOpen = !_searchOpen;
      if (!_searchOpen) {
        _searchController.clear();
        _query = '';
        _matches = const [];
        _matchIndex = 0;
      }
    });
  }

  void _runSearch(String value) {
    final content = _content;
    if (content == null) return;
    final query = value.trim();
    final matches = content.search(query);
    setState(() {
      _query = query.length >= 2 ? query : '';
      _matches = matches;
      _matchIndex = 0;
    });

    // Jump only once typing pauses, so mid-word keystrokes do not yank the
    // reader around.
    _searchDebounce?.cancel();
    if (matches.isEmpty) return;
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted && _matches.isNotEmpty) _jumpToMatch(_matches.first);
    });
  }

  Future<void> _moveMatch(int delta) async {
    if (_matches.isEmpty) return;
    _searchDebounce?.cancel();
    final next = (_matchIndex + delta) % _matches.length;
    setState(() => _matchIndex = next < 0 ? _matches.length - 1 : next);
    await _jumpToMatch(_matches[_matchIndex]);
  }

  // --- Controls -------------------------------------------------------------

  void _changeFontSize(int delta) {
    setState(() {
      _fontSize = (_fontSize + delta).clamp(12, 30);
      _measuredHeights.clear();
      _layoutVersion++;
    });
    _savePreferences();
  }

  void _changeLineHeight(double delta) {
    setState(() {
      _lineHeight = (_lineHeight + delta).clamp(1.2, 2.4);
      _measuredHeights.clear();
      _layoutVersion++;
    });
    _savePreferences();
  }

  void _setTheme(ReaderTheme theme) {
    setState(() => _theme = theme);
    _savePreferences();
  }

  Future<void> _openToc() async {
    final content = _content;
    if (content == null || content.toc.isEmpty) return;
    final current = _currentPage;
    final selected = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: _palette.page,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20.0, 6.0, 20.0, 12.0),
                child: Text(
                  'Contents',
                  style: TextStyle(
                    fontSize: 17.0,
                    fontWeight: FontWeight.w800,
                    color: _palette.text,
                  ),
                ),
              ),
              for (final entry in content.toc)
                ListTile(
                  dense: true,
                  title: Text(
                    entry.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: _palette.text,
                      fontWeight: entry.page == current
                          ? FontWeight.w800
                          : FontWeight.w500,
                    ),
                  ),
                  trailing: Text(
                    '${entry.page}',
                    style: TextStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w700,
                      color: entry.page == current
                          ? _palette.accent
                          : _palette.muted,
                    ),
                  ),
                  onTap: () => Navigator.pop(sheetContext, entry.page),
                ),
            ],
          ),
        );
      },
    );
    if (selected != null && mounted) await _jumpToPage(selected);
  }

  // --- Build ----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    AppThemeScope.of(context);
    final isPremium = EntitlementService.instance.isPremium;
    final isLocked = material.isPremiumOnly && !isPremium;
    final palette = _palette;

    return Scaffold(
      backgroundColor: palette.background,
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
            if (!isLocked && _content != null)
              Text(
                'Page $_currentPage of ${_content!.pages.length}',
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
              tooltip: 'Search',
              icon: Icon(
                Icons.search_rounded,
                color:
                    _searchOpen ? AppColors.primary : AppColors.textSecondary,
              ),
              onPressed: _toggleSearch,
            ),
            IconButton(
              tooltip: 'Contents',
              icon: Icon(Icons.format_list_bulleted_rounded,
                  color: AppColors.textSecondary),
              onPressed: _openToc,
            ),
            PopupMenuButton<_ReaderAction>(
              tooltip: 'Reading options',
              icon: Icon(Icons.text_fields_rounded,
                  color: AppColors.textSecondary),
              color: AppColors.surface,
              onSelected: (action) {
                switch (action) {
                  case _ReaderAction.smallerText:
                    _changeFontSize(-1);
                  case _ReaderAction.largerText:
                    _changeFontSize(1);
                  case _ReaderAction.tighterSpacing:
                    _changeLineHeight(-0.1);
                  case _ReaderAction.looserSpacing:
                    _changeLineHeight(0.1);
                  case _ReaderAction.appTheme:
                    _setTheme(ReaderTheme.app);
                  case _ReaderAction.darkTheme:
                    _setTheme(ReaderTheme.dark);
                  case _ReaderAction.sepiaTheme:
                    _setTheme(ReaderTheme.sepia);
                }
              },
              itemBuilder: (menuContext) => [
                const PopupMenuItem(
                  value: _ReaderAction.smallerText,
                  child: ListTile(
                    leading: Icon(Icons.text_decrease_rounded),
                    title: Text('Smaller text'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const PopupMenuItem(
                  value: _ReaderAction.largerText,
                  child: ListTile(
                    leading: Icon(Icons.text_increase_rounded),
                    title: Text('Larger text'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const PopupMenuItem(
                  value: _ReaderAction.tighterSpacing,
                  child: ListTile(
                    leading: Icon(Icons.vertical_align_center_rounded),
                    title: Text('Tighter spacing'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const PopupMenuItem(
                  value: _ReaderAction.looserSpacing,
                  child: ListTile(
                    leading: Icon(Icons.expand_circle_down_rounded),
                    title: Text('Looser spacing'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: _ReaderAction.appTheme,
                  child: _themeItem('App theme', ReaderTheme.app),
                ),
                PopupMenuItem(
                  value: _ReaderAction.darkTheme,
                  child: _themeItem('Dark', ReaderTheme.dark),
                ),
                PopupMenuItem(
                  value: _ReaderAction.sepiaTheme,
                  child: _themeItem('Sepia', ReaderTheme.sepia),
                ),
              ],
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
              isLocked ? 'PREMIUM' : 'READER',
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
                Column(
                  children: [
                    Expanded(child: _buildReader(palette)),
                    _buildProgressBar(palette),
                  ],
                ),
                if (_searchOpen)
                  Positioned(
                    top: 8.0,
                    left: 12.0,
                    right: 12.0,
                    child: _buildSearchBar(palette),
                  ),
              ],
            ),
    );
  }

  Widget _themeItem(String label, ReaderTheme theme) {
    return ListTile(
      leading: Icon(
        theme == ReaderTheme.app
            ? Icons.brightness_auto_rounded
            : (theme == ReaderTheme.dark
                ? Icons.dark_mode_rounded
                : Icons.menu_book_rounded),
        color: _theme == theme ? AppColors.primary : AppColors.textSecondary,
      ),
      title: Text(
        label,
        style: TextStyle(
          color: _theme == theme ? AppColors.primary : AppColors.textPrimary,
          fontWeight: _theme == theme ? FontWeight.w800 : FontWeight.w500,
        ),
      ),
      trailing: _theme == theme
          ? const Icon(Icons.check_rounded, color: AppColors.primary)
          : null,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildReader(_Palette palette) {
    return FutureBuilder<StudyContent>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _buildError(snapshot.error, palette);
        }
        final content = _content;
        if (content == null || !snapshot.hasData) {
          return _buildLoading(palette);
        }

        if (!_restored) {
          _restored = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _initialPage > 1) {
              _jumpToPage(_initialPage, animate: false);
            }
          });
        }

        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.depth != 0 ||
                notification is! ScrollEndNotification) {
              return false;
            }
            final page = _pageAtOffset(_scrollController.offset);
            if (page != _currentPage) {
              setState(() => _currentPage = page);
              _savePage(page);
            }
            return false;
          },
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(14.0, 8.0, 14.0, 28.0),
            itemCount: content.pages.length,
            itemBuilder: (context, index) =>
                _buildPage(content.pages[index], index, palette),
          ),
        );
      },
    );
  }

  Widget _buildPage(ContentPage page, int index, _Palette palette) {
    final isTargetPage = index == _pendingPage;
    final attachToPage = isTargetPage && _pendingBlock == null;

    return _MeasuredPage(
      key: attachToPage ? _targetKey : null,
      index: index,
      version: _layoutVersion,
      onMeasured: _onPageMeasured,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14.0),
        padding: const EdgeInsets.fromLTRB(14.0, 10.0, 14.0, 16.0),
        decoration: BoxDecoration(
          color: palette.page,
          borderRadius: BorderRadius.circular(14.0),
          border: Border.all(color: palette.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: Row(
                children: [
                  Expanded(child: Divider(color: palette.divider, height: 1)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0),
                    child: Text(
                      'PAGE ${page.page}',
                      style: TextStyle(
                        fontSize: 9.5,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w800,
                        color: palette.muted,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: palette.divider, height: 1)),
                ],
              ),
            ),
            for (var blockIndex = 0;
                blockIndex < page.blocks.length;
                blockIndex++)
              _buildBlock(
                page.blocks[blockIndex],
                index: index,
                blockIndex: blockIndex,
                palette: palette,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBlock(
    ContentBlock block, {
    required int index,
    required int blockIndex,
    required _Palette palette,
  }) {
    final baseStyle = _styleFor(block.type, palette);
    final spans = _query.isEmpty
        ? null
        : _highlightedSpans(block.text, _query, baseStyle);

    Widget child;
    switch (block.type) {
      case BlockType.li:
        child = Padding(
          padding: const EdgeInsets.only(bottom: 3.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 7.0, right: 8.0),
                child: Container(
                  width: 5.0,
                  height: 5.0,
                  decoration: BoxDecoration(
                    color: palette.accent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Expanded(
                child: spans == null
                    ? Text(block.text, style: baseStyle)
                    : Text.rich(TextSpan(children: spans)),
              ),
            ],
          ),
        );
      default:
        child = Padding(
          padding:
              EdgeInsets.only(bottom: block.type == BlockType.p ? 9.0 : 5.0),
          child: spans == null
              ? Text(
                  block.text,
                  style: baseStyle,
                )
              : Text.rich(
                  TextSpan(children: spans),
                ),
        );
    }

    // Only the pending search hit (or page) carries the jump key.
    if (index == _pendingPage && blockIndex == _pendingBlock) {
      return KeyedSubtree(key: _targetKey, child: child);
    }
    return child;
  }

  TextStyle _styleFor(BlockType type, _Palette palette) {
    switch (type) {
      case BlockType.h1:
        return TextStyle(
          fontSize: _fontSize * 1.35,
          height: 1.3,
          fontWeight: FontWeight.w800,
          color: palette.accent,
          letterSpacing: 0.2,
        );
      case BlockType.h2:
        return TextStyle(
          fontSize: _fontSize * 1.15,
          height: 1.35,
          fontWeight: FontWeight.w700,
          color: palette.text,
        );
      case BlockType.h3:
        return TextStyle(
          fontSize: _fontSize * 1.0,
          height: 1.4,
          fontWeight: FontWeight.w700,
          fontStyle: FontStyle.italic,
          color: palette.text,
        );
      case BlockType.li:
        return TextStyle(
          fontSize: _fontSize.toDouble(),
          height: _lineHeight,
          color: palette.text,
        );
      case BlockType.p:
        return TextStyle(
          fontSize: _fontSize.toDouble(),
          height: _lineHeight,
          color: palette.text,
          fontWeight: FontWeight.w400,
        );
    }
  }

  /// Splits [text] so every occurrence of [query] is highlighted.
  List<TextSpan> _highlightedSpans(
    String text,
    String query,
    TextStyle base,
  ) {
    final lower = text.toLowerCase();
    final needle = query.toLowerCase();
    if (needle.isEmpty) return [TextSpan(text: text, style: base)];

    final spans = <TextSpan>[];
    var from = 0;
    while (true) {
      final hit = lower.indexOf(needle, from);
      if (hit < 0) break;
      if (hit > from) {
        spans.add(TextSpan(text: text.substring(from, hit), style: base));
      }
      spans.add(TextSpan(
        text: text.substring(hit, hit + needle.length),
        style: base.copyWith(
          backgroundColor: AppColors.accentLight,
          color: const Color(0xFF1A1A1A),
          fontWeight: FontWeight.w700,
        ),
      ));
      from = hit + needle.length;
    }
    if (from < text.length) {
      spans.add(TextSpan(text: text.substring(from), style: base));
    }
    return spans;
  }

  Widget _buildProgressBar(_Palette palette) {
    final content = _content;
    final progress = content == null || content.pages.isEmpty
        ? 0.0
        : _currentPage / content.pages.length;
    return Container(
      color: palette.background,
      padding: const EdgeInsets.fromLTRB(14.0, 0.0, 14.0, 6.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(3.0),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 3.0,
              backgroundColor: palette.divider,
              valueColor: AlwaysStoppedAnimation<Color>(palette.accent),
            ),
          ),
          const SizedBox(height: 5.0),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                content == null
                    ? ''
                    : '$_currentPage / ${content.pages.length}',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: palette.muted,
                ),
              ),
              Text(
                '${(progress * 100).round()}% read',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: palette.muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(_Palette palette) {
    final total = _matches.length;
    final status = _matches.isEmpty
        ? (_query.isEmpty ? 'Type to search' : 'No matches')
        : '${_matchIndex + 1} of $total';

    return Material(
      elevation: 6.0,
      borderRadius: BorderRadius.circular(14.0),
      color: palette.page,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                autofocus: true,
                textInputAction: TextInputAction.search,
                style: TextStyle(fontSize: 14.0, color: palette.text),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: 'Search this book',
                  hintStyle: TextStyle(color: palette.muted),
                  prefixIcon: Icon(Icons.search_rounded,
                      size: 20.0, color: palette.accent),
                  prefixIconConstraints:
                      const BoxConstraints(minWidth: 34.0, minHeight: 34.0),
                ),
                onChanged: _runSearch,
                onSubmitted: _runSearch,
              ),
            ),
            const SizedBox(width: 6.0),
            Text(
              status,
              style: TextStyle(
                fontSize: 11.0,
                fontWeight: FontWeight.w600,
                color: palette.muted,
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.keyboard_arrow_up_rounded, size: 22.0),
              color: palette.text,
              onPressed: total > 0 ? () => _moveMatch(-1) : null,
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 22.0),
              color: palette.text,
              onPressed: total > 0 ? () => _moveMatch(1) : null,
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close_rounded, size: 20.0),
              color: palette.muted,
              onPressed: _toggleSearch,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoading(_Palette palette) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          const SizedBox(height: 16.0),
          Text(
            'Preparing your book...',
            style: TextStyle(
              color: palette.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(Object? error, _Palette palette) {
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
              'Failed to open this material',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: palette.text,
              ),
            ),
            const SizedBox(height: 6.0),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.0, color: palette.muted),
            ),
          ],
        ),
      ),
    );
  }
}

enum _ReaderAction {
  smallerText,
  largerText,
  tighterSpacing,
  looserSpacing,
  appTheme,
  darkTheme,
  sepiaTheme,
}

/// Reports its own height so the reader can convert page numbers to scroll
/// offsets in a lazily built list.
class _MeasuredPage extends StatefulWidget {
  final int index;
  final int version;
  final void Function(int index, double height) onMeasured;
  final Widget child;

  const _MeasuredPage({
    super.key,
    required this.index,
    required this.version,
    required this.onMeasured,
    required this.child,
  });

  @override
  State<_MeasuredPage> createState() => _MeasuredPageState();
}

class _MeasuredPageState extends State<_MeasuredPage> {
  @override
  void initState() {
    super.initState();
    _scheduleMeasure();
  }

  @override
  void didUpdateWidget(covariant _MeasuredPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.version != widget.version ||
        oldWidget.index != widget.index) {
      _scheduleMeasure();
    }
  }

  void _scheduleMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = context.findRenderObject();
      if (box is! RenderBox || !box.hasSize) return;
      widget.onMeasured(widget.index, box.size.height);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
