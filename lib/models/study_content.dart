import 'dart:convert';

import '../services/secure_material_vault.dart';

/// The block types a converted study volume can contain.
///
/// Mirrors the `type` field written by `tools/convert_materials.py`.
enum BlockType { h1, h2, h3, p, li }

BlockType _parseBlockType(String? raw) {
  switch (raw) {
    case 'h1':
      return BlockType.h1;
    case 'h2':
      return BlockType.h2;
    case 'h3':
      return BlockType.h3;
    case 'li':
      return BlockType.li;
    default:
      return BlockType.p;
  }
}

class ContentBlock {
  final BlockType type;
  final String text;

  const ContentBlock({required this.type, required this.text});

  factory ContentBlock.fromJson(Map<String, dynamic> json) => ContentBlock(
        type: _parseBlockType(json['type'] as String?),
        text: json['text'] as String? ?? '',
      );
}

class ContentPage {
  /// 1-based PDF page number this content came from.
  final int page;
  final List<ContentBlock> blocks;

  const ContentPage({required this.page, required this.blocks});

  factory ContentPage.fromJson(Map<String, dynamic> json) {
    final rawBlocks = json['blocks'] as List<dynamic>? ?? const [];
    return ContentPage(
      page: json['page'] as int? ?? 1,
      blocks: [
        for (final block in rawBlocks)
          ContentBlock.fromJson(block as Map<String, dynamic>),
      ],
    );
  }

  /// Raw character count, used to estimate layout height while jumping.
  int get characterCount =>
      blocks.fold(0, (total, block) => total + block.text.length);
}

class TocEntry {
  final int page;
  final String title;

  const TocEntry({required this.page, required this.title});

  factory TocEntry.fromJson(Map<String, dynamic> json) => TocEntry(
        page: json['page'] as int? ?? 1,
        title: json['title'] as String? ?? '',
      );
}

/// One search hit inside [StudyContent].
class ContentMatch {
  /// Index into [StudyContent.pages].
  final int pageIndex;

  /// Index into that page's blocks.
  final int blockIndex;

  /// Character offset of the hit inside the block's text.
  final int offset;
  final String query;

  const ContentMatch({
    required this.pageIndex,
    required this.blockIndex,
    required this.offset,
    required this.query,
  });

  /// Page number as shown to the reader (1-based).
  int get pageNumber => pageIndex + 1;
}

/// Structured reading content for a study volume, loaded from a bundled
/// JSON asset produced by `tools/convert_materials.py`.
class StudyContent {
  final String id;
  final String title;
  final String sourcePdf;
  final int pageCount;
  final List<TocEntry> toc;
  final List<ContentPage> pages;

  const StudyContent({
    required this.id,
    required this.title,
    required this.sourcePdf,
    required this.pageCount,
    required this.toc,
    required this.pages,
  });

  factory StudyContent.fromJson(Map<String, dynamic> json) {
    final rawPages = json['pages'] as List<dynamic>? ?? const [];
    final rawToc = json['toc'] as List<dynamic>? ?? const [];

    return StudyContent(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      sourcePdf: json['sourcePdf'] as String? ?? '',
      pageCount: json['pageCount'] as int? ?? rawPages.length,
      toc: [
        for (final entry in rawToc)
          TocEntry.fromJson(entry as Map<String, dynamic>),
      ],
      pages: [
        for (final page in rawPages)
          ContentPage.fromJson(page as Map<String, dynamic>),
      ],
    );
  }

  /// Loads and decodes a bundled content asset.
  static Future<StudyContent> loadFromAsset(String assetPath) async {
    final raw = await SecureMaterialVault.instance.openText(assetPath);
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw FormatException('Unexpected content format in $assetPath');
    }
    return StudyContent.fromJson(decoded);
  }

  /// Case-insensitive search across every block.
  ///
  /// Results are ordered by reading order. Capped so a pathological query on
  /// a 500-page book cannot allocate unbounded matches.
  List<ContentMatch> search(String query, {int limit = 400}) {
    final needle = query.trim().toLowerCase();
    if (needle.length < 2) return const [];

    final matches = <ContentMatch>[];
    for (var pageIndex = 0; pageIndex < pages.length; pageIndex++) {
      final blocks = pages[pageIndex].blocks;
      for (var blockIndex = 0; blockIndex < blocks.length; blockIndex++) {
        final haystack = blocks[blockIndex].text.toLowerCase();
        var from = 0;
        while (true) {
          final hit = haystack.indexOf(needle, from);
          if (hit < 0) break;
          matches.add(ContentMatch(
            pageIndex: pageIndex,
            blockIndex: blockIndex,
            offset: hit,
            query: query.trim(),
          ));
          if (matches.length >= limit) return matches;
          from = hit + needle.length;
        }
      }
    }
    return matches;
  }
}
