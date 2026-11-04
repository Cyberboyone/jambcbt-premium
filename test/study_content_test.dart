import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jamb_cbt/models/study_content.dart';
import 'package:jamb_cbt/services/study_materials_service.dart';

void main() {
  group('StudyContent parsing', () {
    final Map<String, dynamic> fixture = {
      'id': 'chem_vol_i',
      'title': 'JAMB Chemistry Volume I',
      'sourcePdf': 'assets/materials/volumes/JAMB_Chemistry_Volume_I.pdf',
      'pageCount': 2,
      'toc': [
        {'page': 1, 'title': 'Chapter 1: Foundations'},
        {'page': 2, 'title': 'Chapter 2: Reactions'},
      ],
      'pages': [
        {
          'page': 1,
          'blocks': [
            {'type': 'h1', 'text': 'CHAPTER 1: FOUNDATIONS'},
            {'type': 'p', 'text': 'The atom is the basic unit of matter.'},
            {'type': 'li', 'text': '• protons carry positive charge'},
          ],
        },
        {
          'page': 2,
          'blocks': [
            {'type': 'totally-unknown', 'text': 'falls back to a paragraph'},
          ],
        },
      ],
    };

    test('parses pages, table of contents and block types', () {
      final content = StudyContent.fromJson(fixture);

      expect(content.id, 'chem_vol_i');
      expect(content.pageCount, 2);
      expect(content.pages, hasLength(2));
      expect(content.pages.first.page, 1);
      expect(content.pages.first.blocks.first.type, BlockType.h1);
      expect(content.pages.first.blocks.last.type, BlockType.li);
      expect(content.pages[1].blocks.single.type, BlockType.p);
      expect(content.toc, hasLength(2));
      expect(content.toc.first.title, 'Chapter 1: Foundations');
      expect(content.pages.first.characterCount, greaterThan(0));
    });

    test('tolerates missing optional fields', () {
      final content = StudyContent.fromJson({
        'pages': [
          {'blocks': []},
        ],
      });

      expect(content.pageCount, 1);
      expect(content.pages, hasLength(1));
      expect(content.pages.single.page, 1);
      expect(content.pages.single.blocks, isEmpty);
      expect(content.toc, isEmpty);
      expect(content.title, '');
    });

    test('search finds matches in reading order, case-insensitively', () {
      final content = StudyContent.fromJson(fixture);

      final matches = content.search('ATOM');
      expect(matches, hasLength(1));
      expect(matches.single.pageIndex, 0);
      expect(matches.single.pageNumber, 1);
      expect(matches.single.blockIndex, 1);
      expect(matches.single.offset, 4);
    });

    test('search ignores short, empty and absent queries', () {
      final content = StudyContent.fromJson(fixture);

      expect(content.search(''), isEmpty);
      expect(content.search('a'), isEmpty);
      expect(content.search('   '), isEmpty);
      expect(content.search('unobtainium'), isEmpty);
    });

    test('search caps the number of returned matches', () {
      final content = StudyContent.fromJson({
        'pageCount': 1,
        'pages': [
          {
            'page': 1,
            'blocks': [
              {'type': 'p', 'text': 'xx xx xx xx xx xx'},
            ],
          },
        ],
      });

      final matches = content.search('xx', limit: 3);
      expect(matches, hasLength(3));
    });
  });

  group('Bundled reading content', () {
    final materials = StudyMaterialsService.instance
        .getAllMaterials()
        .where((material) => material.hasNativeContent)
        .toList();

    test('every material with a contentPath has that file on disk', () {
      // Vacuous while the reader has no bundled content (the course-style
      // volumes carry vector artwork and stay in the PDF viewer); guards any
      // future native-reader material.
      for (final material in materials) {
        expect(File(material.contentPath!).existsSync(), isTrue,
            reason: '${material.id} -> ${material.contentPath} is missing');
        expect(material.assetPath.endsWith('.pdf'), isTrue);
      }
    });

    test('every bundled content file parses and matches its material', () {
      for (final material in materials) {
        final decoded =
            jsonDecode(File(material.contentPath!).readAsStringSync());
        expect(decoded, isA<Map<String, dynamic>>(),
            reason: material.contentPath);

        final content = StudyContent.fromJson(decoded as Map<String, dynamic>);
        expect(content.id, isNotEmpty, reason: material.contentPath);
        expect(content.pageCount, content.pages.length,
            reason: material.contentPath);
        expect(content.pages, isNotEmpty, reason: material.contentPath);
        expect(content.toc, isNotEmpty, reason: material.contentPath);

        // Pages stay in strict 1-based reading order so resume maths holds.
        for (var i = 0; i < content.pages.length; i++) {
          expect(content.pages[i].page, i + 1,
              reason: '${material.contentPath} page index $i');
        }
        expect(content.pages.first.blocks, isNotEmpty,
            reason: material.contentPath);
      }
    });

    test('Physics volumes keep their PDFs (they contain figures)', () {
      final physics = materials.where((m) => m.subject == 'Physics');
      expect(physics, isEmpty);
    });
  });
}
