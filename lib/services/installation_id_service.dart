import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../config/constants.dart';

/// Manages anonymous, cryptographically random device installation identity.
/// Complies with security requirements: zero hardware identifiers (no IMEI, Android ID, or MAC).
class InstallationIdService {
  static final InstallationIdService _instance =
      InstallationIdService._internal();
  factory InstallationIdService() => _instance;
  InstallationIdService._internal();

  String? _cachedId;

  /// Retrieves the existing Installation ID or securely generates a new UUID v4 on first run.
  Future<String> getInstallationId() async {
    if (_cachedId != null && _cachedId!.isNotEmpty) {
      return _cachedId!;
    }

    final box = Hive.box(AppConstants.settingsBox);
    String? storedId = box.get(AppConstants.installationIdKey) as String?;

    if (storedId == null || storedId.trim().isEmpty) {
      storedId = const Uuid().v4();
      await box.put(AppConstants.installationIdKey, storedId);
    }

    _cachedId = storedId;
    return storedId;
  }

  /// Synchronous getter if already loaded
  String get currentInstallationId => _cachedId ?? 'unknown_device';
}
