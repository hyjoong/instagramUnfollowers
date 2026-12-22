import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:file_picker/file_picker.dart';
import 'file_handler.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'dart:io';
import 'ads/admob_config.dart';
import 'export_folder.dart';
import 'l10n/app_locale.dart';
import 'recap/recap_haptic.dart';
import 'recap/recap_share.dart';
import 'hidden/hidden_accounts.dart';
import 'webview_recovery.dart';
import 'pull_to_refresh.dart';

class WebViewService {
  /// Web origin; development builds point it elsewhere with
  /// `--dart-define=TRACKFOLLOWS_URL=...`. The language path goes after it.
  static const webOrigin = String.fromEnvironment(
    'TRACKFOLLOWS_URL',
    defaultValue: 'https://trackfollows.com',
  );

  WebViewController? controller;
  AppLocaleStore? _localeStore;
  final FileHandler fileHandler = FileHandler();
  final RecapHapticHandler _recapHaptic = RecapHapticHandler();
  late FlutterLocalNotificationsPlugin notificationsPlugin;
  final bool _isWebViewReady = false;
  Function()? onFilePickRequested;
  Function()? onResetComplete;
  Function()? onAnalysisComplete;

  /// 메인 페이지를 네트워크 문제로 못 불러왔는지. 화면이 다시 시도 버튼을 보여 줍니다.
  final loadError = ValueNotifier<bool>(false);
  bool _errorInThisLoad = false;
  bool _recovering = false;

  Future<void> initializeWebView({
    Function()? onFilePickRequested,
    Function()? onResetComplete,
    Function()? onAnalysisComplete,
    AppLocaleStore? localeStore,
  }) async {
    _localeStore = localeStore;
    this.onFilePickRequested = onFilePickRequested;
    this.onResetComplete = onResetComplete;
    this.onAnalysisComplete = onAnalysisComplete;

    // 로컬 알림 플러그인 초기화
    _initializeNotifications();

    // 웹 분석 기록이 앱 버전별로 나뉘도록 플랫폼과 버전을 웹에 알려 줍니다.
    String appVersion = '';
    try {
      final info = await PackageInfo.fromPlatform();
      appVersion = '${info.version}+${info.buildNumber}';
    } catch (_) {}
    final platform = Platform.isIOS ? 'ios' : 'android';
    final hiddenStore = HiddenAccountsStore.instance;
    // 앱 화면에서 숨긴 계정을 다시 보이게 하면, 열려 있는 웹 결과에도 바로 반영합니다.
    hiddenStore.addListener(() {
      final data = hiddenStore.data;
      if (!hiddenStore.lastChangeFromApp || data == null) return;
      controller
          ?.runJavaScript(hiddenAccountsUpdateScript(hiddenAccountsToJson(data)))
          .catchError((Object e) => debugPrint('HiddenAccounts: not delivered: $e'));
    });

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // 로딩 진행률 업데이트
          },
          onPageStarted: (String url) {
            _errorInThisLoad = false;
          },
          // The web switches language with client-side navigation
          // (pushState), which does not fire onPageFinished.
          onUrlChange: (UrlChange change) {
            final url = change.url;
            if (url != null) _rememberWebLocale(url);
          },
          onPageFinished: (String url) async {
            // Android는 로드가 실패해도 오류 페이지로 onPageFinished가 옵니다.
            if (!_errorInThisLoad) loadError.value = false;
            _rememberWebLocale(url);
            // 페이지 로딩 완료 후 Flutter 식별자 재설정
            // 숨긴 계정은 앱 화면에서 바뀔 수 있어서 페이지를 열 때마다 새로 넣습니다.
            final hidden = await hiddenStore.load();
            await controller?.runJavaScript(appContextScript(
              platform,
              appVersion,
              hiddenAccounts: hidden == null ? null : hiddenAccountsToJson(hidden),
            ));
            // 맨 위에서 아래로 당기면 새로고침합니다.
            await controller
                ?.runJavaScript(pullToRefreshScript)
                .catchError((Object e) => debugPrint('PullToRefresh: $e'));
            await controller?.runJavaScript('''
              if (!window.isFlutterWebView) {
                window.isFlutterWebView = true;
                window.flutterApp = true;
                console.log('Flutter WebView re-initialized');
              }
              window.sendToFlutter = function(data) {
                if (window.Flutter) {
                  window.Flutter.postMessage(JSON.stringify(data));
                }
              };
              window.notifyFlutterAnalysisComplete = function(analysisData) {
                window.sendToFlutter({
                  type: 'detailed_analysis_complete',
                  data: analysisData
                });
              };
            ''');
          },
          onNavigationRequest: (NavigationRequest request) {
            // 웹뷰에는 뒤로 가기 버튼이 없어서, 사이트 밖 링크를 웹뷰 안에서 열면 돌아올 수 없습니다.
            // 메인 화면이 사이트 밖으로 나가려 하면 스토어 앱·인앱 브라우저·외부 앱으로 넘깁니다.
            if (!request.isMainFrame) return NavigationDecision.navigate;
            final mode = externalLaunchMode(request.url);
            if (mode == null) return NavigationDecision.navigate;
            launchUrl(Uri.parse(request.url), mode: mode).catchError((error) {
              debugPrint('External link failed: $error');
              return false;
            });
            return NavigationDecision.prevent;
          },
          onWebResourceError: (WebResourceError error) {
            debugPrint(
                'WebView error: ${error.errorCode} ${error.errorType} ${error.description}');
            switch (classifyWebError(
              type: error.errorType,
              code: error.errorCode,
              isForMainFrame: error.isForMainFrame,
              isIOS: Platform.isIOS,
            )) {
              case WebLoadProblem.processGone:
                unawaited(reloadPage());
              case WebLoadProblem.offline:
                _errorInThisLoad = true;
                loadError.value = true;
              case null:
                break;
            }
          },
        ),
      )
      ..addJavaScriptChannel(
        'Flutter',
        onMessageReceived: (JavaScriptMessage message) {
          _handleJavaScriptMessage(message.message);
        },
      )
      ..addJavaScriptChannel(
        'unfollowerNotification',
        onMessageReceived: (JavaScriptMessage message) {
          debugPrint(
              'Received message from unfollowerNotification channel: ${message.message}');
          _handleUnfollowerNotification(message.message);
        },
      )
      ..addJavaScriptChannel(
        'FilePicker',
        onMessageReceived: (JavaScriptMessage message) {
          debugPrint('File picker requested');
          onFilePickRequested?.call();
        },
      )
      ..addJavaScriptChannel(
        'ResetComplete',
        onMessageReceived: (JavaScriptMessage message) {
          debugPrint('Reset complete');
          onResetComplete?.call();
        },
      )
      ..addJavaScriptChannel(
        hiddenAccountsChannelName,
        onMessageReceived: (JavaScriptMessage message) {
          // 웹에서 계정을 숨기거나 다시 보이게 하면 전체 목록을 보냅니다.
          unawaited(hiddenStore.handleWebMessage(message.message));
        },
      )
      ..addJavaScriptChannel(
        recapShareChannelName,
        onMessageReceived: (JavaScriptMessage message) {
          // 연말 리캡 카드 이미지를 공유 시트로 열거나 사진 앱에 저장합니다.
          // 저장 요청이면 결과를 웹에 알려 웹이 안내를 띄웁니다.
          unawaited(() async {
            final result = await handleRecapShareMessage(message.message);
            if (result != null) {
              await controller
                  ?.runJavaScript(recapSaveResultScript(result))
                  .catchError((Object e) =>
                      debugPrint('RecapShare: result not delivered: $e'));
            }
          }());
        },
      )
      ..addJavaScriptChannel(
        pullToRefreshChannelName,
        onMessageReceived: (JavaScriptMessage message) {
          debugPrint('PullToRefresh: reload');
          unawaited(HapticFeedback.mediumImpact());
          unawaited(reloadPage());
        },
      )
      ..addJavaScriptChannel(
        recapHapticChannelName,
        onMessageReceived: (JavaScriptMessage message) {
          // 연말 결산에서 장을 넘길 때 짧게 진동합니다.
          unawaited(_recapHaptic.handle(message.message));
        },
      );

    // Web ad components can suppress placements before the SDK renders them.
    // Keep web placements hidden even if native consent is denied or no ad
    // fills. Falling back to AdFit would bypass the native consent decision.
    if (AdMobConfig.current.enabled) {
      final userAgent = await controller!.getUserAgent() ?? '';
      await controller!.setUserAgent(
        '$userAgent ${AdMobConfig.nativeAdsUserAgent}'.trim(),
      );
    }

    await controller!.loadRequest(
      Uri.parse(webUrlFor(webOrigin, localeStore?.value ?? fallbackLocale)),
    );

    // Android에서 <input type="file"> 지원
    if (Platform.isAndroid) {
      final androidController =
          controller!.platform as AndroidWebViewController;
      androidController
          .setOnShowFileSelector((FileSelectorParams params) async {
        if (ExportFolder.isFolderRequest(params.acceptTypes)) {
          try {
            final zip = await ExportFolder.pick();
            return [if (zip != null) Uri.file(zip.path).toString()];
          } on PlatformException catch (e) {
            debugPrint('ExportFolder: $e');
            // 폴더 선택 창이 없는 기기에서만 아래의 파일 선택 창으로 넘어갑니다.
            if (e.code != 'no_picker') return [];
          }
        }
        // 웹의 accept(.zip,.json,.html)를 따라 선택 창을 거릅니다.
        // 필터가 없으면 사진·PDF까지 보여서 잘못된 파일 업로드가 잦았습니다(iOS는 accept를 따름).
        final extensions = allowedExtensionsFromAccept(params.acceptTypes);
        final allowMultiple = params.mode == FileSelectorMode.openMultiple;
        FilePickerResult? result;
        try {
          result = extensions.isEmpty
              ? await FilePicker.platform
                  .pickFiles(allowMultiple: allowMultiple)
              : await FilePicker.platform.pickFiles(
                  type: FileType.custom,
                  allowedExtensions: extensions,
                  allowMultiple: allowMultiple,
                );
        } catch (_) {
          // 일부 기기에서 확장자 필터가 실패하면 예전처럼 전체 파일을 보여 줍니다.
          result =
              await FilePicker.platform.pickFiles(allowMultiple: allowMultiple);
        }
        if (result == null) return [];
        return result.files
            .where((file) => file.path != null)
            .map((file) => Uri.file(file.path!).toString())
            .toList();
      });
    }

    // iOS에서 미디어 재생 설정
    if (Platform.isIOS) {
      // iOS에서는 별도 설정이 필요하지 않음
    }
  }

  /// `window.trackFollowsContext`를 채우는 스크립트입니다. 웹 분석 기록은 이 값으로
  /// 앱 플랫폼과 버전을 구분합니다. 버전 형식이 이상하면 버전은 넣지 않습니다.
  /// How a main-frame navigation to [url] should leave the WebView, or null
  /// to stay in the WebView (our own site and blank/data pages).
  ///
  /// - App Store / Play Store pages open in the store app.
  /// - Other web pages open in an in-app browser that has a close button.
  /// - Other schemes (mailto:, tel:, itms-apps:, market:, intent:) go to the app that handles them.
  static LaunchMode? externalLaunchMode(String url,
      {String origin = webOrigin}) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    final scheme = uri.scheme.toLowerCase();
    if (scheme == 'about' ||
        scheme == 'data' ||
        scheme == 'blob' ||
        scheme == 'javascript' ||
        scheme.isEmpty) {
      return null;
    }
    if (scheme != 'http' && scheme != 'https') {
      return LaunchMode.externalApplication;
    }
    final host = uri.host.toLowerCase();
    final siteHost = (Uri.tryParse(origin)?.host ?? '').toLowerCase();
    if (host.isEmpty || _isSameSite(host, siteHost)) return null;
    if (_isStoreHost(host)) return LaunchMode.externalApplication;
    return LaunchMode.inAppBrowserView;
  }

  static bool _isSameSite(String host, String siteHost) {
    if (siteHost.isEmpty) return false;
    final bare = siteHost.startsWith('www.') ? siteHost.substring(4) : siteHost;
    return host == bare || host.endsWith('.$bare');
  }

  static bool _isStoreHost(String host) =>
      host == 'apps.apple.com' ||
      host == 'itunes.apple.com' ||
      host == 'play.google.com';

  static const hiddenAccountsChannelName = 'HiddenAccounts';

  /// 웹이 숨긴 계정 목록을 다시 읽게 하는 이벤트 이름 (웹 lib/hidden-accounts.ts와 같음)
  static const hiddenAccountsEvent = 'trackfollows:hidden-accounts';

  /// 앱 화면에서 바뀐 숨긴 계정 목록을 열려 있는 웹 페이지에 넘깁니다.
  static String hiddenAccountsUpdateScript(Map<String, Object> hiddenAccounts) =>
      'if (window.trackFollowsContext) { window.trackFollowsContext.hiddenAccounts = ${jsonEncode(hiddenAccounts)}; } '
      'window.dispatchEvent(new Event("$hiddenAccountsEvent"));';

  static String appContextScript(
    String platform,
    String appVersion, {
    Map<String, Object>? hiddenAccounts,
    bool recapStory = instagramAppId != '',
  }) {
    final safePlatform = platform == 'ios' ? 'ios' : 'android';
    final validVersion =
        RegExp(r'^\d+(\.\d+){0,3}(\+[0-9A-Za-z.-]+)?$').hasMatch(appVersion) &&
            appVersion.length <= 40;
    final context = <String, Object>{
      'platform': safePlatform,
      if (validVersion) 'appVersion': appVersion,
      // RecapShare가 type "save"(사진 앱에 바로 저장)를 받는다는 표시. 웹은 이게 있을 때만 save를 보냅니다.
      'recapSave': true,
      // RecapShare가 type "story"(인스타 스토리 바로 열기)를 받는다는 표시. 빌드에 인스타그램용
      // 앱 ID가 있을 때만 넣습니다. 인스타그램이 없는 기기에서는 앱이 공유 시트로 대신 엽니다.
      if (recapStory) 'recapStory': true,
      // 압축을 푼 폴더를 통째로 고를 수 있다는 표시. 웹은 이게 있을 때만 앱에서 폴더 고르기 버튼을 보여 줍니다.
      if (safePlatform == 'android') 'folderPick': true,
      // 숨긴 계정을 앱이 저장한다는 표시. 앱에 저장된 목록이 아직 없으면 웹이 웹뷰 저장소의 목록을 한 번 보냅니다.
      'hiddenAccountsSync': true,
      if (hiddenAccounts != null) 'hiddenAccounts': hiddenAccounts,
    };
    // 웹은 이미 화면을 그린 뒤라서, 숨긴 계정 목록을 다시 읽으라고 알립니다.
    return 'window.trackFollowsContext = ${jsonEncode(context)}; '
        'window.dispatchEvent(new Event("$hiddenAccountsEvent"));';
  }

  /// `<input accept>` 값(".zip", "application/json" 등)을 파일 선택 창 확장자 목록으로 바꿉니다.
  /// 알 수 없는 값만 있으면 빈 목록을 돌려 전체 파일을 보여 줍니다.
  static List<String> allowedExtensionsFromAccept(List<String> acceptTypes) {
    const mimeToExtension = {
      'application/zip': 'zip',
      'application/x-zip-compressed': 'zip',
      'application/json': 'json',
      'text/html': 'html',
    };
    final result = <String>{};
    for (final raw in acceptTypes.expand((value) => value.split(','))) {
      final type = raw.trim().toLowerCase();
      if (type.isEmpty) continue;
      if (type.startsWith('.')) {
        final ext = type.substring(1);
        if (RegExp(r'^[a-z0-9]{1,10}$').hasMatch(ext)) result.add(ext);
      } else if (mimeToExtension.containsKey(type)) {
        result.add(mimeToExtension[type]!);
      }
    }
    return result.toList();
  }

  /// When the user switches language on the web (another `/{locale}` path on
  /// our origin), keep that choice for the next launch and the native screens.
  void _rememberWebLocale(String url) {
    final store = _localeStore;
    final uri = Uri.tryParse(url);
    if (store == null || uri == null) return;
    if (uri.host != Uri.parse(webOrigin).host) return;
    final webLocale = localeFromWebUrl(url);
    if (webLocale != store.value) unawaited(store.select(webLocale));
  }

  String get _homeUrl =>
      webUrlFor(webOrigin, _localeStore?.value ?? fallbackLocale);

  /// 지금 페이지를 다시 불러옵니다(우리 사이트가 아니면 첫 화면). 겹쳐 부르면 한 번만 합니다.
  Future<void> reloadPage() async {
    final c = controller;
    if (c == null || _recovering) return;
    _recovering = true;
    try {
      String? current;
      try {
        current = await c.currentUrl();
      } catch (_) {}
      await c.loadRequest(Uri.parse(
        recoveryUrl(currentUrl: current, origin: webOrigin, homeUrl: _homeUrl),
      ));
    } catch (e) {
      debugPrint('WebView reload failed: $e');
    } finally {
      _recovering = false;
    }
  }

  /// 앱으로 돌아왔을 때: 못 불러온 상태였거나 페이지가 확실히 비어 있으면 다시 불러옵니다.
  /// 확인 스크립트가 실패하면 건드리지 않습니다(보던 결과를 잃지 않게). 프로세스 종료는
  /// onWebResourceError가 따로 처리합니다.
  Future<void> recoverAfterResume() async {
    final c = controller;
    if (c == null) return;
    if (loadError.value) return reloadPage();
    try {
      final result = await c.runJavaScriptReturningResult(pageAliveScript);
      if (isPageBlank(result)) await reloadPage();
    } catch (e) {
      debugPrint('WebView check failed: $e');
    }
  }

  /// Reopens the web app in [locale] unless the page is already in it (a
  /// switch made on the web itself leaves the page where it is).
  Future<void> showLocale(Locale locale) async {
    final current = await controller?.currentUrl();
    final uri = current == null ? null : Uri.tryParse(current);
    if (uri != null &&
        uri.host == Uri.parse(webOrigin).host &&
        localeFromWebUrl(current!) == locale) {
      return;
    }
    await controller?.loadRequest(Uri.parse(webUrlFor(webOrigin, locale)));
  }

  void _initializeNotifications() {
    try {
      notificationsPlugin = FlutterLocalNotificationsPlugin();

      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings initializationSettings =
          InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS,
      );

      notificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          // 알림 탭 시 처리
          debugPrint('Notification tapped: ${response.payload}');
        },
      );
    } catch (e) {
      debugPrint('Failed to initialize notifications: $e');
    }
  }

  void _handleJavaScriptMessage(String message) {
    try {
      final data = Map<String, dynamic>.from(
          jsonDecode(message) as Map<String, dynamic>);

      // 분석은 앱을 보고 있는 동안 바로 끝나므로 완료 알림은 띄우지 않는다.
      if (data['type'] == 'detailed_analysis_complete') {
        _saveDetailedAnalysisToHistory(data['data']);
      }
    } catch (e) {
      debugPrint('Failed to handle JavaScript message: $e');
    }
  }

  void _handleUnfollowerNotification(String message) {
    try {
      final data = Map<String, dynamic>.from(
          jsonDecode(message) as Map<String, dynamic>);

      // 분석은 앱을 보고 있는 동안 바로 끝나므로 완료 알림은 띄우지 않는다.
      if (data['type'] == 'detailed_analysis_complete') {
        _saveDetailedAnalysisToHistory(data['data']);
      }
    } catch (e) {
      debugPrint('Failed to handle unfollower notification: $e');
    }
  }

  void _saveDetailedAnalysisToHistory(Map<String, dynamic> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      const historyKey = 'analysis_history';

      // 기존 히스토리 가져오기
      final existingHistoryJson = prefs.getStringList(historyKey) ?? [];
      final existingHistory = existingHistoryJson
          .map((json) => Map<String, dynamic>.from(jsonDecode(json)))
          .toList();

      // 새로운 분석 결과 생성
      final newAnalysis = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'timestamp': data['timestamp'] ?? DateTime.now().toIso8601String(),
        'unfollowersCount': data['unfollowersCount'] ?? 0,
        'fansCount': data['fansCount'] ?? 0,
        'mutualCount': data['mutualCount'] ?? 0,
        'totalFollowers': data['totalFollowers'] ?? 0,
        'totalFollowing': data['totalFollowing'] ?? 0,
        'unfollowers': data['unfollowers'] ?? [],
        'fans': data['fans'] ?? [],
        'mutualFollows': data['mutualFollows'] ?? [],
        // 웹이 파일 이름에서 읽은 내보낸 날(YYYY-MM-DD). 히스토리 비교 순서에 씁니다.
        if (data['exportDate'] is String) 'exportDate': data['exportDate'],
      };

      // 새 분석을 맨 앞에 추가
      existingHistory.insert(0, newAnalysis);

      // 최대 50개까지만 유지
      if (existingHistory.length > 50) {
        existingHistory.removeRange(50, existingHistory.length);
      }

      // JSON으로 변환하여 저장
      final historyJson =
          existingHistory.map((item) => jsonEncode(item)).toList();

      await prefs.setStringList(historyKey, historyJson);

      debugPrint('Analysis history saved successfully');

      // 분석 완료 콜백 호출
      onAnalysisComplete?.call();
    } catch (e) {
      debugPrint('Failed to save analysis history: $e');
    }
  }

  Future<bool> canGoBack() async {
    try {
      return await controller?.canGoBack() ?? false;
    } catch (e) {
      debugPrint('Failed to check if can go back: $e');
      return false;
    }
  }

  Future<void> goBack() async {
    try {
      await controller?.goBack();
    } catch (e) {
      debugPrint('Failed to go back: $e');
    }
  }

  Future<bool> setFileInWebView(
      String fileName, String fileData, String fileType) async {
    try {
      if (!_isWebViewReady) {
        debugPrint('WebView is not ready yet');
        return false;
      }

      await controller?.runJavaScript('''
        // 파일 데이터를 웹뷰에 전달
        if (window.setFileData) {
          window.setFileData('$fileName', '$fileData', '$fileType');
        } else {
          console.log('setFileData function not found');
        }
      ''');
      return true;
    } catch (e) {
      debugPrint('Failed to set file in WebView: $e');
      return false;
    }
  }
}
