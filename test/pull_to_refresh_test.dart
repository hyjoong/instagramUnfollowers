import 'package:flutter_test/flutter_test.dart';
import 'package:trackfollows/pull_to_refresh.dart';

void main() {
  test('script installs once per page and reports through the app channel', () {
    expect(
        pullToRefreshScript, contains('if (window.__tfPullToRefresh) return;'));
    expect(pullToRefreshScript,
        contains('window.$pullToRefreshChannelName.postMessage'));
    expect(pullToRefreshScript,
        contains('var THRESHOLD = $pullToRefreshThreshold'));
  });

  test(
      'script never blocks scrolling and skips dialogs and inner scrolled lists',
      () {
    // passive 리스너만 써서 원래 스크롤·바운스를 막지 않습니다.
    expect(pullToRefreshScript, isNot(contains('preventDefault')));
    expect(
        pullToRefreshScript, contains('[role="dialog"],[aria-modal="true"]'));
    expect(pullToRefreshScript, contains('n.scrollTop > 0'));
  });
}
