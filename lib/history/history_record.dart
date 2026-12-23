import 'dart:convert';

/// 저장된 분석 기록 하나를 풉니다. 읽을 수 없으면 null이라, 기록 하나가 깨져도
/// 나머지는 그대로 쓸 수 있습니다.
Map<String, dynamic>? decodeHistoryRecord(String raw) {
  try {
    return Map<String, dynamic>.from(jsonDecode(raw));
  } catch (_) {
    return null;
  }
}
