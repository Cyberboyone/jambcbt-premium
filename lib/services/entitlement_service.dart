import 'dart:convert';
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
              '[EntitlementService] Stored entitlement failed cryptographic validation.');
        }
      } else {
        _isPremium = false;
        _currentEntitlement = null;
      }
    } catch (e) {
      debugPrint(
          '[EntitlementService] Error during startup entitlement verification: $e');
      _isPremium = false;
      _currentEntitlement = null;
    }

    _initialized = true;
    notifyListeners();
  }

  /// Cryptographically verifies an Ed25519-signed entitlement.
  bool verifyEntitlement(
      Entitlement entitlement, String expectedInstallationId) {
    try {
      // 1. Verify product and lifetime status
      if (entitlement.productId != 'jamb_cbt_premium') return false;
      if (entitlement.entitlementType != 'lifetime') return false;

      // 2. Verify binding to THIS device installation
      if (entitlement.installationId != expectedInstallationId) {
        debugPrint('[EntitlementService] Installation ID mismatch!');
        return false;
      }

      // 3. Verify signature
      final canonicalPayload = entitlement.toCanonicalJson();
      final signatureBytes = _hexToBytes(entitlement.signatureHex);
      final publicKeyBytes = _hexToBytes(AppConstants.entitlementPublicKeyHex);

      if (signatureBytes.length != 64 || publicKeyBytes.length != 32) {
        debugPrint(
            '[EntitlementService] Invalid signature or public key byte length.');
        return false;
      }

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
