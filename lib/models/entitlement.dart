import 'dart:convert';

/// Represents a cryptographically verifiable offline entitlement.
class Entitlement {
  final String productId;
  final String entitlementType;
  final String activationId;
  final String installationId;
  final int issuedAt;
  final int version;
  final String signatureHex;

  const Entitlement({
    required this.productId,
    required this.entitlementType,
    required this.activationId,
    required this.installationId,
    required this.issuedAt,
    required this.version,
    required this.signatureHex,
  });

  /// Canonical JSON representation for deterministic Ed25519 signature verification
  String toCanonicalJson() {
    return jsonEncode({
      'product_id': productId,
      'entitlement_type': entitlementType,
      'activation_id': activationId,
      'installation_id': installationId,
      'issued_at': issuedAt,
      'v': version,
    });
  }

  Map<String, dynamic> toMap() {
    return {
      'product_id': productId,
      'entitlement_type': entitlementType,
      'activation_id': activationId,
      'installation_id': installationId,
      'issued_at': issuedAt,
      'v': version,
      'signature_hex': signatureHex,
    };
  }

  factory Entitlement.fromMap(Map<dynamic, dynamic> map) {
    return Entitlement(
      productId: map['product_id'] as String? ?? 'jamb_cbt_premium',
      entitlementType: map['entitlement_type'] as String? ?? 'lifetime',
      activationId: map['activation_id'] as String? ?? '',
      installationId: map['installation_id'] as String? ?? '',
      issuedAt: (map['issued_at'] as num?)?.toInt() ?? 0,
      version: (map['v'] as num?)?.toInt() ?? 1,
      signatureHex: map['signature_hex'] as String? ?? '',
    );
  }

  bool get isLifetime => entitlementType == 'lifetime';

  DateTime get issuedDate =>
      DateTime.fromMillisecondsSinceEpoch(issuedAt * 1000);
}
