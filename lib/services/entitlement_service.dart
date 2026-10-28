import 'dart:convert';
// ignore: unnecessary_import
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ed25519_edwards/ed25519_edwards.dart' as ed;
import '../config/constants.dart';
import '../models/entitlement.dart';
import 'installation_id_service.dart';

/// Offline-first cryptographic entitlement verification service.
/// Uses Ed25519 public key cryptography to guarantee that only entitlements signed
/// by the official Supabase backend can activate lifetime Premium.
class EntitlementService extends ChangeNotifier {
  static final EntitlementService instance = EntitlementService._internal();
  factory EntitlementService() => instance;
  EntitlementService._internal();

  bool _initialized = false;
  bool _isPremium = false;
  Entitlement? _currentEntitlement;

  bool get isPremium => _isPremium;
  Entitlement? get currentEntitlement => _currentEntitlement;

  /// Initializes the service during app launch and verifies persisted entitlements offline.
  /// Never relies solely on a local boolean flag — always cryptographically re-verifies
  /// the stored signed entitlement payload against this installation's ID and public key.
  Future<void> init() async {
    if (_initialized) return;

    try {
      final box = Hive.box(AppConstants.settingsBox);
      final rawData = box.get(AppConstants.entitlementKey);

      if (rawData != null && rawData is Map) {
        final entitlement = Entitlement.fromMap(rawData);
        final installationId =
            await InstallationIdService().getInstallationId();

        // Cryptographically verify persisted entitlement against local device binding
        final isValid = verifyEntitlement(entitlement, installationId);
        if (isValid) {
          _isPremium = true;
          _currentEntitlement = entitlement;
          debugPrint(
              '[EntitlementService] Valid lifetime Premium entitlement verified offline.');
        } else {
          _isPremium = false;
          _currentEntitlement = null;
          debugPrint(
              '[EntitlementService] Stored entitlement failed cryptographic validation. Failing closed.');
        }
      } else {
        _isPremium = false;
        _currentEntitlement = null;
      }
    } catch (e) {
      debugPrint(
          '[EntitlementService] Error during startup entitlement verification: $e');
      // Fail closed on error:
      _isPremium = false;
      _currentEntitlement = null;
    }

    _initialized = true;
    notifyListeners();
  }

  /// Cryptographically verifies an Ed25519-signed entitlement.
  /// Returns false (fails closed) if any claim is missing, altered, or fails signature check.
  bool verifyEntitlement(
    Entitlement? entitlement,
    String expectedInstallationId, {
    String? publicKeyHex,
  }) {
    if (entitlement == null) return false;

    try {
      // 1. Verify product identifier matches exactly
      if (entitlement.productId != 'jamb_cbt_premium') {
        debugPrint(
            '[EntitlementService] Product ID mismatch: ${entitlement.productId}');
        return false;
      }

      // 2. Verify entitlement type represents lifetime access
      if (entitlement.entitlementType != 'lifetime') {
        debugPrint(
            '[EntitlementService] Entitlement type is not lifetime: ${entitlement.entitlementType}');
        return false;
      }

      // 3. Verify required non-empty claims
      if (entitlement.activationId.trim().isEmpty ||
          entitlement.installationId.trim().isEmpty ||
          entitlement.issuedAt <= 0 ||
          entitlement.version < 1) {
        debugPrint(
            '[EntitlementService] Missing or invalid required entitlement claims.');
        return false;
      }

      // 4. Verify binding to THIS device installation
      if (expectedInstallationId.trim().isEmpty ||
          entitlement.installationId != expectedInstallationId) {
        debugPrint('[EntitlementService] Installation ID mismatch!');
        return false;
      }

      // 5. Decode public key and signature
      final keyToUse = publicKeyHex ?? AppConstants.entitlementPublicKeyHex;
      final cleanSig =
          entitlement.signatureHex.replaceAll(RegExp(r'[^0-9a-fA-F]'), '');
      final cleanPubKey = keyToUse.replaceAll(RegExp(r'[^0-9a-fA-F]'), '');

      if (cleanSig.length != 128 || cleanPubKey.length != 64) {
        debugPrint(
            '[EntitlementService] Invalid signature or public key hex length.');
        return false;
      }

      final signatureBytes = _hexToBytes(cleanSig);
      final publicKeyBytes = _hexToBytes(cleanPubKey);

      if (signatureBytes.length != 64 || publicKeyBytes.length != 32) {
        debugPrint(
            '[EntitlementService] Invalid signature or public key byte length.');
        return false;
      }

      // 6. Verify deterministic canonical JSON payload with public key only
      final canonicalPayload = entitlement.toCanonicalJson();
      final pubKey = ed.PublicKey(publicKeyBytes);
      final msgBytes = Uint8List.fromList(utf8.encode(canonicalPayload));

      final verified = ed.verify(pubKey, msgBytes, signatureBytes);
      return verified;
    } catch (e) {
      debugPrint('[EntitlementService] Verification exception: $e');
      return false;
    }
  }

  /// Verifies and commits a newly received server entitlement into persistent offline storage.
  /// If verification fails, it fails closed and does NOT persist or grant premium.
  Future<bool> storeVerifiedEntitlement(Entitlement entitlement) async {
    final installationId = await InstallationIdService().getInstallationId();
    final isValid = verifyEntitlement(entitlement, installationId);

    if (!isValid) {
      debugPrint(
          '[EntitlementService] Refusing to persist invalid entitlement signature.');
      return false;
    }

    final box = Hive.box(AppConstants.settingsBox);
    await box.put(AppConstants.entitlementKey, entitlement.toMap());

    _isPremium = true;
    _currentEntitlement = entitlement;
    notifyListeners();
    return true;
  }

  /// Clears entitlement locally (e.g., if revoked or full reset)
  Future<void> clearEntitlement() async {
    final box = Hive.box(AppConstants.settingsBox);
    await box.delete(AppConstants.entitlementKey);
    _isPremium = false;
    _currentEntitlement = null;
    notifyListeners();
  }

  static Uint8List _hexToBytes(String hex) {
    final clean = hex.replaceAll(RegExp(r'[^0-9a-fA-F]'), '');
    final result = Uint8List(clean.length ~/ 2);
    for (int i = 0; i < clean.length; i += 2) {
      result[i ~/ 2] = int.parse(clean.substring(i, i + 2), radix: 16);
    }
    return result;
  }
}
