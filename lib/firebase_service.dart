import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class FirebaseService {
  static bool _isInitialized = false;

  static Future<void> initializeFirebase() async {
    if (_isInitialized) {
      return; // 이미 초기화되었으면 중복 초기화 방지
    }

    try {
      await Firebase.initializeApp();
      _isInitialized = true;
    } catch (e) {
      // Firebase 초기화 실패 시에도 앱이 계속 실행되도록 함
      debugPrint('Firebase initialization failed: $e');
    }
  }

  Future<void> initializeMessaging() async {
    try {
      // Firebase가 초기화되지 않았으면 초기화
      if (!_isInitialized) {
        await initializeFirebase();
      }

      // 알림 권한은 여기서 묻지 않습니다. 사용자가 재분석 알림을 켤 때만
      // RecheckReminderController가 묻습니다.

      // 포그라운드 메시지 핸들러
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        // 포그라운드에서 메시지 수신 시 처리
      });

      // 백그라운드 메시지 핸들러
      FirebaseMessaging.onBackgroundMessage(
          _firebaseMessagingBackgroundHandler);
    } catch (e) {
      // 메시징 초기화 실패 시에도 앱이 계속 실행되도록 함
      debugPrint('Firebase messaging initialization failed: $e');
    }
  }
}

// 백그라운드 메시지 핸들러 (최상위 레벨 함수여야 함)
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // 백그라운드에서 메시지 수신 시 처리
}
