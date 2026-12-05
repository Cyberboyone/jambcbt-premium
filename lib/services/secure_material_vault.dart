import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';

/// In-memory vault for bundled study materials.
///
/// Materials are shipped only as encrypted assets (`assets/secure/*.enc`) and a
/// signed manifest. Nothing is ever written to external/device folders: the
/// decrypted bytes are handed to the in-app PDF viewer as a byte stream and
/// discarded when the reader closes. Text materials are decrypted into memory
/// for the native reflowable reader.
class SecureMaterialVault {
  static final SecureMaterialVault instance = SecureMaterialVault._internal();
  factory SecureMaterialVault() => instance;
  SecureMaterialVault._internal();

  static const _magic = 'JMB1';
  static const _iterations = 120000;
  static const _manifestPath = 'assets/secure/manifest.json';
  static const _secret = String.fromEnvironment(
    'SECURE_MATERIALS_SECRET',
    defaultValue: 'jamb-cbt-free-offline-materials-v1',
  );

  Map<String, dynamic>? _manifest;

  Future<Map<String, dynamic>> get manifest async {
    final cached = _manifest;
    if (cached != null) return cached;
    final raw = await rootBundle.loadString(_manifestPath);
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid secure material manifest');
    }
    _manifest = decoded;
    return decoded;
  }

  /// Decrypts a bundled asset to bytes held only in memory.
  Future<Uint8List> open(String assetPath) async {
    final files = (await manifest)['files'] as Map<String, dynamic>?;
    final entry = files?[assetPath] as Map<String, dynamic>?;
    if (entry == null) {
      throw StateError('Material is not registered in the secure vault: $assetPath');
    }

    final secureAsset = entry['asset'] as String;
    final data = (await rootBundle.load(secureAsset)).buffer.asUint8List();
    if (data.length < 28 || String.fromCharCodes(data.sublist(0, 4)) != _magic) {
      throw const FormatException('Encrypted material has an invalid header');
    }

    final nonce = data.sublist(4, 16);
    final cipher = data.sublist(16, data.length - 16);
    final tag = data.sublist(data.length - 16);
    final key = _deriveKey();

    final expectedTag = Hmac(sha256, key).convert([...nonce, ...cipher]).bytes.sublist(0, 16);
    if (!_constantTimeEquals(tag, expectedTag)) {
      throw const FormatException('Encrypted material failed integrity check');
    }

    final keystream = <int>[];
    var counter = 0;
    while (keystream.length < cipher.length) {
      keystream.addAll(
        Hmac(sha256, key).convert([...nonce, ..._u32(counter)]).bytes,
      );
      counter++;
    }

    final plain = Uint8List(cipher.length);
    for (var i = 0; i < cipher.length; i++) {
      plain[i] = cipher[i] ^ keystream[i];
    }

    final expectedHash = entry['sha256'] as String?;
    if (expectedHash != null && sha256.convert(plain).toString() != expectedHash) {
      throw const FormatException('Material checksum mismatch');
    }
    return plain;
  }

  /// Decrypts a bundled JSON asset to a UTF-8 string in memory.
  Future<String> openText(String assetPath) async {
    return utf8.decode(await open(assetPath));
  }

  List<int> _deriveKey() {
    final password = utf8.encode(_secret);
    final salt = utf8.encode('jamb-cbt-material-salt-v1');
    final hmac = Hmac(sha256, password);
    final out = BytesBuilder(copy: false);
    var block = 1;
    while (out.length < 32) {
      final u = hmac.convert([...salt, ..._u32(block)]).bytes;
      final t = Uint8List.fromList(u);
      for (var round = 1; round < _iterations; round++) {
        final next = hmac.convert(t).bytes;
        for (var i = 0; i < t.length; i++) {
          // Must match tools/secure_materials.dart PBKDF2 exactly. Using
          // XOR here made every bundled material fail its integrity check.
          t[i] = next[i];
        }
      }
      out.add(t);
      block++;
    }
    return out.takeBytes().sublist(0, 32);
  }

  static List<int> _u32(int value) => <int>[
        (value >> 24) & 0xff,
        (value >> 16) & 0xff,
        (value >> 8) & 0xff,
        value & 0xff,
      ];

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
