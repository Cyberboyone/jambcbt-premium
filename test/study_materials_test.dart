import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jamb_cbt/models/study_material.dart';
import 'package:jamb_cbt/services/study_materials_service.dart';

void main() {
  group('Study Materials & Library Tests', () {
    final service = StudyMaterialsService.instance;

    test('Catalog contains all 18 JAMB study volumes', () {
      final volumes = service.getByCategory(MaterialCategory.volume);
      expect(volumes.length, greaterThanOrEqualTo(18));

      final physicsVols = volumes.where((v) => v.subject == 'Physics').toList();
      final chemVols = volumes.where((v) => v.subject == 'Chemistry').toList();
      final bioVols = volumes.where((v) => v.subject == 'Biology').toList();
      final engVols =
          volumes.where((v) => v.subject == 'Use of English').toList();
      final litGuide =
          volumes.where((v) => v.subject == 'Literature in English').toList();

      expect(physicsVols.length, equals(4)); // Volume I to IV
      expect(chemVols.length, equals(3)); // Volume I to III
      expect(bioVols.length, equals(5)); // Volume I to V
      expect(engVols.length, equals(5)); // Volume I to V
      expect(litGuide.length, equals(1)); // Lekki Headmaster Guide
    });

    test('Catalog contains all official JAMB past question books', () {
      final pqs = service.getByCategory(MaterialCategory.pastQuestion);
      expect(pqs.length, greaterThanOrEqualTo(10));

      final subjects = pqs.map((p) => p.subject).toSet();
      expect(subjects.contains('Use of English'), isTrue);
      expect(subjects.contains('Mathematics'), isTrue);
      expect(subjects.contains('Biology'), isTrue);
      expect(subjects.contains('Chemistry'), isTrue);
      expect(subjects.contains('Physics'), isTrue);
      expect(subjects.contains('Economics'), isTrue);
      expect(subjects.contains('Government'), isTrue);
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

      final searchOptics = service.search('Optics');
      expect(searchOptics.isNotEmpty, isTrue);
      expect(searchOptics.first.title, contains('Volume III'));

      final searchChem = service.search('Chemistry');
      expect(searchChem.length, greaterThanOrEqualTo(3));
    });

    test('Free preview materials are available without Premium', () {
      final allMaterials = service.getAllMaterials();
      final freePreviews = allMaterials.where((m) => !m.isPremiumOnly).toList();
      expect(freePreviews.isNotEmpty, isTrue);
      expect(
          freePreviews.any((m) => m.title.contains('Use of English')), isTrue);
    });

    test('Every catalog entry points at a PDF that actually exists', () {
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
