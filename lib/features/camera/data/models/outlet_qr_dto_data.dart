part of '../../camera.dart';

class OutletQrDtoData {
  final String rcs;
  final int? outletId;
  final String? sessionId;
  final String? type;

  const OutletQrDtoData({
    required this.rcs,
    this.outletId,
    this.sessionId,
    this.type,
  });

  static OutletQrDtoData fromScanText(String text) {
    final trimmed = text.trim();

    if (trimmed.startsWith('{')) {
      return fromJson(jsonDecode(trimmed) as Map<String, dynamic>);
    }

    final jwtPayload = _decodeJwtPayload(trimmed);
    if (jwtPayload != null) {
      return fromJwtPayload(jwtPayload);
    }

    return fromJson(jsonDecode(trimmed) as Map<String, dynamic>);
  }

  static OutletQrDtoData fromJson(Map<String, dynamic> json) {
    return OutletQrDtoData(
      rcs: json['outletRcs'] as String,
      outletId: _parseInt(json['tmrId']),
      sessionId: json['sessionId'] as String?,
      type: json['actionType'] ?? json['actionTypes'] ?? json['tokenPurpose'],
    );
  }

  static OutletQrDtoData fromJwtPayload(Map<String, dynamic> payload) {
    return OutletQrDtoData(
      rcs: payload['outletRcs'] as String,
      outletId: _parseInt(payload['sub'] ?? payload['tmrId']),
      sessionId: payload['jti'] ?? payload['sessionId'] as String?,
      type: payload['tokenPurpose'] ?? payload['actionType'] ?? payload['actionTypes'],
    );
  }

  static Map<String, dynamic>? _decodeJwtPayload(String token) {
    final parts = token.split('.');
    if (parts.length < 2) {
      return null;
    }

    try {
      final normalized = base64Url.normalize(parts[1]);
      return jsonDecode(utf8.decode(base64Url.decode(normalized))) as Map<String, dynamic>;
    } on Object {
      return null;
    }
  }

  static int? _parseInt(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is int) {
      return value;
    }
    if (value is String) {
      return int.tryParse(value);
    }
    return null;
  }
}