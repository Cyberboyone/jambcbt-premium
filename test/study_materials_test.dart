import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jamb_cbt/models/study_material.dart';
import 'package:jamb_cbt/services/study_materials_service.dart';

void main() {
  group('Study Materials & Library Tests', () {
    final service = StudyMaterialsService.instance;

    test('Catalog contains all 37 course-style study-note volumes', () {
      final volumes = service.getByCategory(MaterialCategory.volume);
      expect(volumes.length, 37);

      final subjects = volumes.map((v) => v.subject).toSet();
      expect(subjects, hasLength(14));
      expect(
          subjects,
          containsAll(<String>[
            'Use of English',
            'Mathematics',
            'Biology',
            'Chemistry',
            'Physics',
            'Literature in English',
            'Economics',
            'Government',
            'Commerce',
            'Financial Accounting',
            'Agricultural Science',
            'Geography',
            'Computer Studies',
            'Physical and Health Education',
          ]));

      // One free preview so non-premium users can try the library.
      expect(volumes.any((v) => !v.isPremiumOnly), isTrue);
    });

    test('Free preview leads the list, then volumes are A-Z by subject', () {
      final volumes = service.getByCategory(MaterialCategory.volume);

      // The one material that needs no upgrade is shown first, so a
      // non-premium user lands on something they can actually open.
      expect(volumes.first.id, 'use_of_english_vol_1');
      expect(volumes.first.isPremiumOnly, isFalse);

      // Everything after it stays grouped alphabetically by subject.
      final rest = volumes.skip(1).map((v) => v.subject).toList();
      final sorted = [...rest]
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
      expect(rest, sorted,
          reason: 'volumes must be grouped alphabetically by subject');

      // Within a subject, volume numbers must ascend (Vol 1 before Vol 2...).
      for (var i = 1; i < volumes.length; i++) {
        if (volumes[i].subject != volumes[i - 1].subject) continue;
        final prev = int.parse(volumes[i - 1].id.split('_vol_').last);
        final current = int.parse(volumes[i].id.split('_vol_').last);
        expect(current, greaterThan(prev),
            reason: '${volumes[i].subject} volumes out of order');
      }

      // Exactly one free preview: Use of English Volume 1.
      final free = volumes.where((v) => !v.isPremiumOnly).toList();
      expect(free.map((v) => v.id), ['use_of_english_vol_1']);
    });

    test('Past-question tab holds the 13-paper drop, A-Z by subject', () {
      final papers = service.getByCategory(MaterialCategory.pastQuestion);
      expect(papers.length, 13);

      final subjects = papers.map((p) => p.subject).toList();
      final sorted = [...subjects]
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
      expect(subjects, sorted,
          reason: 'past-question papers must be grouped alphabetically');

      // Same gating as volumes: everything here needs the upgrade.
      expect(papers.every((p) => p.isPremiumOnly), isTrue);
    });

    test('Catalog contains top Nigerian university Post-UTME papers', () {
      final postUtme = service.getByCategory(MaterialCategory.postUtme);
      expect(postUtme.isNotEmpty, isTrue);

      final institutions = postUtme.map((p) => p.institution).toSet();
      expect(
          institutions.any((i) => i != null && i.contains('UNILAG')), isTrue);
      expect(institutions.any((i) => i != null && i.contains('UI')), isTrue);
      expect(
          institutions.any((i) => i != null && i.contains('UNILORIN')), isTrue);
      expect(institutions.any((i) => i != null && i.contains('OAU')), isTrue);
      expect(institutions.any((i) => i != null && i.contains('ABU')), isTrue);
    });

    test('Search finds materials accurately by subject, title, and university',
        () {
      final searchUnilag = service.search('UNILAG');
      expect(searchUnilag.isNotEmpty, isTrue);

      final searchPhysics = service.search('Physics');
      expect(searchPhysics.isNotEmpty, isTrue);
      expect(searchPhysics.first.subject, contains('Physics'));

      expect(service.search('zzz-no-such-material'), isEmpty);
      // Blank queries return the whole catalog (search box cleared).
      expect(service.search('   ').length, service.getAllMaterials().length);
    });

    test('Every catalog entry points at a PDF that actually exists', () {
      expect(service.getAllMaterials(), isNotEmpty);
      for (final material in service.getAllMaterials()) {
        expect(material.assetPath, endsWith('.pdf'), reason: material.id);
        expect(
          File(material.assetPath).existsSync(),
          isTrue,
          reason: '${material.id} -> ${material.assetPath} is not bundled',
        );
      }
    });
  });
}
