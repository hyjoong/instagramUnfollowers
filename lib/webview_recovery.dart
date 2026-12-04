// 백그라운드에 뒀다가 앱으로 돌아왔을 때 웹 화면이 비어 있거나 못 불러온 상태로 남지 않게 합니다.
//
// - iOS는 메모리가 부족하면 백그라운드 앱의 웹 콘텐츠 프로세스를 끝냅니다. 앱은 살아 있어서
//   돌아오면 흰 화면만 남습니다. 플러그인이 이를 webContentProcessTerminated 오류로 알려 줍니다.
// - 네트워크가 끊긴 채 페이지를 열면 로드가 실패한 채로 남습니다.
import 'package:webview_flutter/webview_flutter.dart';

enum WebLoadProblem {
  /// 웹 프로세스가 끝나 페이지가 사라짐. 바로 다시 불러옵니다.
  processGone,

  /// 네트워크 문제로 메인 페이지를 못 불러옴. 다시 시도 화면을 보여 줍니다.
  offline,
}

// iOS(NSURLErrorDomain)에서 연결 문제로 보는 코드.
const _iosNetworkErrorCodes = {
  -1001, // timedOut
  -1003, // cannotFindHost
  -1004, // cannotConnectToHost
  -1005, // networkConnectionLost
  -1006, // dnsLookupFailed
  -1009, // notConnectedToInternet
  -1018, // internationalRoamingOff
  -1020, // dataNotAllowed
  -1200, // secureConnectionFailed
};

// Android에서 연결 문제로 보는 유형.
const _androidNetworkErrorTypes = {
  WebResourceErrorType.hostLookup,
  WebResourceErrorType.connect,
  WebResourceErrorType.timeout,
  WebResourceErrorType.io,
  WebResourceErrorType.failedSslHandshake,
};

/// 웹뷰 오류가 화면 복구가 필요한 문제인지 가립니다. 이미지·광고 같은 하위 리소스 오류나
/// 사용자가 다른 곳으로 이동해 취소된 로드(iOS -999, 102)는 null입니다.
WebLoadProblem? classifyWebError({
  required WebResourceErrorType? type,
  required int code,
  required bool? isForMainFrame,
  required bool isIOS,
}) {
  if (type == WebResourceErrorType.webContentProcessTerminated ||
      type == WebResourceErrorType.webViewInvalidated) {
    return WebLoadProblem.processGone;
  }
  if (isForMainFrame != true) return null;
  final network = isIOS
      ? _iosNetworkErrorCodes.contains(code)
      : _androidNetworkErrorTypes.contains(type);
  return network ? WebLoadProblem.offline : null;
}

/// 페이지에 내용이 있으면 'ok'를 돌려주는 스크립트. 프로세스가 끝난 뒤에는 빈 문서가 되어 'blank'입니다.
const pageAliveScript =
    "(document.body && document.body.childElementCount > 0 && location.href !== 'about:blank') ? 'ok' : 'blank'";

/// [pageAliveScript]가 빈 페이지라고 답했는지(플랫폼에 따라 따옴표가 붙기도 함).
/// 결과가 없거나 알 수 없으면 false: 확실할 때만 다시 불러옵니다.
bool isPageBlank(Object? result) =>
    result != null && result.toString().replaceAll('"', '') == 'blank';

/// 다시 불러올 주소. 지금 주소가 우리 사이트면 그대로, 아니면(빈 페이지·외부) 첫 화면으로.
String recoveryUrl({
  required String? currentUrl,
  required String origin,
  required String homeUrl,
}) {
  final current = currentUrl == null ? null : Uri.tryParse(currentUrl);
  if (current != null && current.host.isNotEmpty && current.host == Uri.parse(origin).host) {
    return currentUrl!;
  }
  return homeUrl;
}
