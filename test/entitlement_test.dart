import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:ed25519_edwards/ed25519_edwards.dart' as ed;
import 'package:jamb_cbt/models/entitlement.dart';
import 'package:jamb_cbt/services/entitlement_service.dart';

Uint8List hexToBytes(String hex) {
  final clean = hex.replaceAll(RegExp(r'[^0-9a-fA-F]'), '');
  final result = Uint8List(clean.length ~/ 2);
  for (int i = 0; i < clean.length; i += 2) {
    result[i ~/ 2] = int.parse(clean.substring(i, i + 2), radix: 16);
  }
  return result;
}

String bytesToHex(Uint8List bytes) {
  return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

void main() {
  group('Cryptographic Entitlement Tests', () {
    const testPrivKeyHex =
        'b1a147771f15ee883b4ef20ebfa94a5e2a4bfdfb7b41e9003af4cb82fdd1ba6c';
    const testInstallationId = 'test-device-uuid-12345';

    test('Valid Ed25519 signature verifies successfully', () {
      final entitlementWithoutSig = const Entitlement(
        productId: 'jamb_cbt_premium',
        entitlementType: 'lifetime',
        activationId: 'act-uuid-999',
        installationId: testInstallationId,
        issuedAt: 1740657600,
        version: 1,
        signatureHex: '',
      );

      // Sign the canonical payload using RFC 8032 key generated from seed
      final canonicalJson = entitlementWithoutSig.toCanonicalJson();
      final privKey = ed.newKeyFromSeed(hexToBytes(testPrivKeyHex));
      final sigBytes =
          ed.sign(privKey, Uint8List.fromList(utf8.encode(canonicalJson)));
      final sigHex = bytesToHex(sigBytes);

      final signedEntitlement = Entitlement(
        productId: entitlementWithoutSig.productId,
        entitlementType: entitlementWithoutSig.entitlementType,
        activationId: entitlementWithoutSig.activationId,
        installationId: entitlementWithoutSig.installationId,
        issuedAt: entitlementWithoutSig.issuedAt,
        version: entitlementWithoutSig.version,
        signatureHex: sigHex,
      );

      final isValid = EntitlementService.instance.verifyEntitlement(
        signedEntitlement,
        testInstallationId,
      );

      expect(isValid, isTrue);
    });

    test('Tampered entitlement payload is rejected', () {
      final valid = const Entitlement(
        productId: 'jamb_cbt_premium',
        entitlementType: 'lifetime',
        activationId: 'act-uuid-999',
        installationId: testInstallationId,
        issuedAt: 1740657600,
        version: 1,
        signatureHex: '',
      );

      final canonicalJson = valid.toCanonicalJson();
      final privKey = ed.newKeyFromSeed(hexToBytes(testPrivKeyHex));
      final sigBytes =
          ed.sign(privKey, Uint8List.fromList(utf8.encode(canonicalJson)));
      final sigHex = bytesToHex(sigBytes);

      // Attacker attempts to change activationId
      final tamperedEntitlement = Entitlement(
        productId: 'jamb_cbt_premium',
        entitlementType: 'lifetime',
        activationId: 'act-uuid-tampered',
        installationId: testInstallationId,
        issuedAt: 1740657600,
        version: 1,
        signatureHex: sigHex,
      );

      final isValid = EntitlementService.instance.verifyEntitlement(
        tamperedEntitlement,
        testInstallationId,
      );

      expect(isValid, isFalse);
    });

    test('Entitlement bound to another installation is rejected', () {
      final valid = const Entitlement(
        productId: 'jamb_cbt_premium',
        entitlementType: 'lifetime',
        activationId: 'act-uuid-999',
        installationId: 'device-A',
        issuedAt: 1740657600,
        version: 1,
        signatureHex: '',
      );

      final canonicalJson = valid.toCanonicalJson();
      final privKey = ed.newKeyFromSeed(hexToBytes(testPrivKeyHex));
      final sigBytes =
          ed.sign(privKey, Uint8List.fromList(utf8.encode(canonicalJson)));
      final sigHex = bytesToHex(sigBytes);

      final entitlementForDeviceA = Entitlement(
        productId: 'jamb_cbt_premium',
        entitlementType: 'lifetime',
        activationId: 'act-uuid-999',
        installationId: 'device-A',
        issuedAt: 1740657600,
        version: 1,
        signatureHex: sigHex,
      );

      // Testing verification on Device B
      final isValid = EntitlementService.instance.verifyEntitlement(
        entitlementForDeviceA,
        'device-B', // Different device
      );

      expect(isValid, isFalse);
    });

    test('Entitlement serialization and deserialization roundtrip', () {
      final original = const Entitlement(
        productId: 'jamb_cbt_premium',
        entitlementType: 'lifetime',
        activationId: 'test-act-id',
        installationId: 'test-inst-id',
        issuedAt: 1740000000,
        version: 1,
        signatureHex: 'deadbeef1234',
      );

      final map = original.toMap();
      final restored = Entitlement.fromMap(map);

      expect(restored.productId, equals(original.productId));
      expect(restored.entitlementType, equals(original.entitlementType));
      expect(restored.activationId, equals(original.activationId));
      expect(restored.installationId, equals(original.installationId));
      expect(restored.issuedAt, equals(original.issuedAt));
      expect(restored.version, equals(original.version));
      expect(restored.signatureHex, equals(original.signatureHex));
      expect(restored.isLifetime, isTrue);
    });
  });
}
