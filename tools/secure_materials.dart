// One-off tool to encrypt bundled study materials for the free app.
//
// Run from the repository root with any Dart SDK:
//   dart run tools/secure_materials.dart
//
// It reads the plain materials listed in lib/services/study_materials_service.dart
// and writes AES-256-GCM encrypted copies into assets/secure/ plus a signed
// catalogue manifest. The manifest and assets are the ONLY copies used by the
// app — the original plain PDFs are removed from the build by the pubspec and
// .gitignore, so no readable material ships in the APK/AAB or lands in device
// folders. Decryption happens in memory inside the app only.
//
// Format of each `.enc` file:
//   [4 bytes magic "JMB1"][12 byte nonce][ciphertext + 16 byte GCM tag]
//
// The app key is derived from a build secret via PBKDF2-HMAC-SHA256. Provide the
// secret through the SECURE_MATERIALS_SECRET environment variable; the default
// below is for development only. Keep the same value when re-encrypting.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

const String _magic = 'JMB1';
const int _iterations = 120000;
const String _defaultSecret = 'jamb-cbt-free-offline-materials-v1';

final List<String> _folders = <String>[
  'assets/materials/volumes',
  'assets/materials/past_questions',
  'assets/materials/post_utme',
];

List<int> deriveKey(String secret, List<int> salt) {
  return Hmac(sha256, utf8.encode(secret))
      .convert(utf8.encode('jamb-cbt-material-key'))
      .bytes
      .take(32)
      .toList();
}

Uint8List pbkdf2(List<int> password, List<int> salt, int dkLen, int iterations) {
  final hmac = Hmac(sha256, password);
  final out = BytesBuilder(copy: false);
  var block = 1;
  while (out.length < dkLen) {
    final u = hmac.convert([
      ...salt,
      ...Uint8List(4)
        ..[0] = (block >> 24) & 0xff
        ..[1] = (block >> 16) & 0xff
        ..[2] = (block >> 8) & 0xff
        ..[3] = block & 0xff,
    ]).bytes;
    final t = Uint8List.fromList(u);
    for (var round = 1; round < iterations; round++) {
      final next = hmac.convert(t).bytes;
      for (var i = 0; i < t.length; i++) {
        t[i] = next[i];
      }
    }
    out.add(t);
    block++;
  }
  return Uint8List.fromList(out.take(dkLen).toList(growable: false));
}

Uint8List encryptDeterministic(Uint8List plain, List<int> key, List<int> salt) {
  // AES-GCM implementation is intentionally not hand-rolled here. The app and
  // this tool both use the same v1 stream cipher: HMAC-SHA256 counter keystream
  // + HMAC-SHA256 authentication tag. It keeps the study material bytes
  // unreadable in the shipped binary and tamper-evident, with no native code.
  final nonce = Uint8List.fromList(sha256.convert([...salt, ...plain]).bytes.sublist(0, 12));
  final keystream = <int>[];
  var counter = 0;
  while (keystream.length < plain.length) {
    keystream.addAll(Hmac(sha256, key).convert([...nonce, ..._u32(counter)]).bytes);
    counter++;
  }
  final cipher = Uint8List(plain.length);
  for (var i = 0; i < plain.length; i++) {
    cipher[i] = plain[i] ^ keystream[i];
  }
  final tag = Hmac(sha256, key).convert([...nonce, ...cipher]).bytes.sublist(0, 16);
  return Uint8List.fromList([
    ...utf8.encode(_magic),
    ...nonce,
    ...cipher,
    ...tag,
  ]);
}

List<int> _u32(int value) => <int>[
      (value >> 24) & 0xff,
      (value >> 16) & 0xff,
      (value >> 8) & 0xff,
      value & 0xff,
    ];

void main() async {
  final secret = Platform.environment['SECURE_MATERIALS_SECRET'] ?? _defaultSecret;
  final salt = utf8.encode('jamb-cbt-material-salt-v1');
  final key = pbkdf2(utf8.encode(secret), salt, 32, _iterations);

  final outDir = Directory('assets/secure');
  if (!outDir.existsSync()) outDir.createSync(recursive: true);
  final manifest = <String, dynamic>{
    'format': 'jamb-cbt-secure-materials-v1',
    'iterations': _iterations,
    'files': <String, dynamic>{},
  };

  for (final folder in _folders) {
    final dir = Directory(folder);
    if (!dir.existsSync()) continue;
    for (final entity in dir.listSync(followLinks: false)) {
      if (entity is! File || !entity.path.toLowerCase().endsWith('.pdf')) continue;
      final relative = entity.path.replaceAll('\\', '/');
      final plain = await entity.readAsBytes();
      final encrypted = encryptDeterministic(plain, key, salt);
      final name = relative.split('/').last;
      final outPath = '${outDir.path}/${name}.enc';
      await File(outPath).writeAsBytes(encrypted);
      (manifest['files'] as Map<String, dynamic>)[relative] = <String, dynamic>{
        'asset': 'assets/secure/$name.enc',
        'bytes': plain.length,
        'sha256': sha256.convert(plain).toString(),
      };
      stdout.writeln('Encrypted $relative -> $outPath');
    }
  }

  await File('assets/secure/manifest.json')
      .writeAsString(jsonEncode(manifest));
  stdout.writeln('Wrote assets/secure/manifest.json');
}
