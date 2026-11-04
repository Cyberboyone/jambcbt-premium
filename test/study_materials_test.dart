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

    test('Past-question books await their replacement drop', () {
      expect(service.getByCategory(MaterialCategory.pastQuestion), isEmpty);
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
