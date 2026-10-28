import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:ed25519_edwards/ed25519_edwards.dart' as ed;
import 'package:jamb_cbt/config/constants.dart';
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

String bytesToHex(List<int> bytes) {
  return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
}

void main() {
  group('Cryptographic Entitlement Tests', () {
    // Generate an ephemeral keypair in memory for safe unit testing
    // (Never hardcode production private keys in test files!)
    late ed.KeyPair testKeyPair;
    late String testPubKeyHex;
    const testInstallationId = 'test-device-uuid-12345';

    setUpAll(() {
      testKeyPair = ed.generateKey();
      testPubKeyHex = bytesToHex(testKeyPair.publicKey.bytes);
    });

    Entitlement createSignedEntitlement({
      String productId = 'jamb_cbt_premium',
      String entitlementType = 'lifetime',
      String activationId = 'act-uuid-999',
      String installationId = testInstallationId,
      int issuedAt = 1740657600,
      int version = 1,
      ed.PrivateKey? signingKey,
    }) {
      final base = Entitlement(
        productId: productId,
        entitlementType: entitlementType,
        activationId: activationId,
        installationId: installationId,
        issuedAt: issuedAt,
        version: version,
        signatureHex: '',
      );

      final canonicalJson = base.toCanonicalJson();
      final key = signingKey ?? testKeyPair.privateKey;
      final sigBytes =
          ed.sign(key, Uint8List.fromList(utf8.encode(canonicalJson)));
      final sigHex = bytesToHex(sigBytes);

      return Entitlement(
        productId: productId,
        entitlementType: entitlementType,
        activationId: activationId,
        installationId: installationId,
        issuedAt: issuedAt,
        version: version,
        signatureHex: sigHex,
      );
    }

    test('Valid Ed25519 signature verifies successfully', () {
      final signedEntitlement = createSignedEntitlement();

      final isValid = EntitlementService.instance.verifyEntitlement(
        signedEntitlement,
        testInstallationId,
        publicKeyHex: testPubKeyHex,
      );

      expect(isValid, isTrue);
    });

    test('Tampered activationId payload is rejected', () {
      final signedEntitlement = createSignedEntitlement();

      // Attacker attempts to tamper with activationId without a valid signature
      final tampered = Entitlement(
        productId: signedEntitlement.productId,
        entitlementType: signedEntitlement.entitlementType,
        activationId: 'tampered-uuid-hacked',
        installationId: signedEntitlement.installationId,
        issuedAt: signedEntitlement.issuedAt,
        version: signedEntitlement.version,
        signatureHex: signedEntitlement.signatureHex,
      );

      final isValid = EntitlementService.instance.verifyEntitlement(
        tampered,
        testInstallationId,
        publicKeyHex: testPubKeyHex,
      );

      expect(isValid, isFalse);
    });

    test('Tampered issuedAt timestamp is rejected', () {
      final signedEntitlement = createSignedEntitlement();

      final tampered = Entitlement(
        productId: signedEntitlement.productId,
        entitlementType: signedEntitlement.entitlementType,
        activationId: signedEntitlement.activationId,
        installationId: signedEntitlement.installationId,
        issuedAt: 9999999999,
        version: signedEntitlement.version,
        signatureHex: signedEntitlement.signatureHex,
      );

      final isValid = EntitlementService.instance.verifyEntitlement(
        tampered,
        testInstallationId,
        publicKeyHex: testPubKeyHex,
      );

      expect(isValid, isFalse);
    });

    test('Invalid / corrupted signature is rejected', () {
      final signedEntitlement = createSignedEntitlement();

      // Corrupt the signature hex
      final corruptedSig = '00' * 64;
      final tampered = Entitlement(
        productId: signedEntitlement.productId,
        entitlementType: signedEntitlement.entitlementType,
        activationId: signedEntitlement.activationId,
        installationId: signedEntitlement.installationId,
        issuedAt: signedEntitlement.issuedAt,
        version: signedEntitlement.version,
        signatureHex: corruptedSig,
      );

      final isValid = EntitlementService.instance.verifyEntitlement(
        tampered,
        testInstallationId,
        publicKeyHex: testPubKeyHex,
      );

      expect(isValid, isFalse);
    });

    test('Entitlement signed with an untrusted private key is rejected', () {
      // Generate an unauthorized foreign keypair
      final foreignKeyPair = ed.generateKey();
      final signedWithForeign =
          createSignedEntitlement(signingKey: foreignKeyPair.privateKey);

      final isValid = EntitlementService.instance.verifyEntitlement(
        signedWithForeign,
        testInstallationId,
        publicKeyHex: testPubKeyHex,
      );

      expect(isValid, isFalse);
    });

    test('Entitlement bound to another installation is rejected', () {
      final signedForDeviceA =
          createSignedEntitlement(installationId: 'device-installation-A');

      // Attempting to verify on Device B
      final isValid = EntitlementService.instance.verifyEntitlement(
        signedForDeviceA,
        'device-installation-B',
        publicKeyHex: testPubKeyHex,
      );

      expect(isValid, isFalse);
    });

    test('Wrong product ID is rejected', () {
      final wrongProduct =
          createSignedEntitlement(productId: 'other_unauthorized_app');

      final isValid = EntitlementService.instance.verifyEntitlement(
        wrongProduct,
        testInstallationId,
        publicKeyHex: testPubKeyHex,
      );

      expect(isValid, isFalse);
    });

    test('Non-lifetime entitlement type is rejected', () {
      final subscriptionEntitlement =
          createSignedEntitlement(entitlementType: 'monthly_subscription');

      final isValid = EntitlementService.instance.verifyEntitlement(
        subscriptionEntitlement,
        testInstallationId,
        publicKeyHex: testPubKeyHex,
      );

      expect(isValid, isFalse);
    });

    test('Null or malformed entitlement fails closed', () {
      expect(
        EntitlementService.instance.verifyEntitlement(null, testInstallationId,
            publicKeyHex: testPubKeyHex),
        isFalse,
      );

      final emptyClaims = const Entitlement(
        productId: 'jamb_cbt_premium',
        entitlementType: 'lifetime',
        activationId: '',
        installationId: '',
        issuedAt: 0,
        version: 0,
        signatureHex: '',
      );

      expect(
        EntitlementService.instance.verifyEntitlement(
          emptyClaims,
          testInstallationId,
          publicKeyHex: testPubKeyHex,
        ),
        isFalse,
      );
    });

    test('AppConstants production public key format is valid', () {
      final pubKeyHex = AppConstants.entitlementPublicKeyHex;
      expect(pubKeyHex.length, equals(64));
      final bytes = hexToBytes(pubKeyHex);
      expect(bytes.length, equals(32));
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
