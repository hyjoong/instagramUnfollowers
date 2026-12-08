// 웹뷰 홈에서 맨 위에서 아래로 당기면 새로고침합니다.
//
// 웹뷰는 플랫폼 뷰라 Flutter RefreshIndicator가 제스처를 받지 못하고,
// webview_flutter는 iOS·Android 모두 당겨서 새로고침을 제공하지 않습니다.
// 그래서 페이지에 작은 스크립트를 넣어 당김을 감지하고, 표시기를 그린 뒤
// [pullToRefreshChannelName] 채널로 앱에 새로고침을 요청합니다.

const pullToRefreshChannelName = 'PullToRefresh';

/// 손가락 이동 거리의 절반만큼 표시기가 내려오고, 이 거리를 넘기고 놓으면 새로고침합니다.
const pullToRefreshThreshold = 70;

/// 페이지마다 한 번만 설치됩니다. 다음 경우에는 당겨도 새로고침하지 않습니다.
/// - 페이지가 맨 위가 아닐 때
/// - 대화상자(role=dialog, aria-modal)가 열려 있을 때
/// - 손가락이 스크롤된 안쪽 목록이나 고정(fixed) 요소 위에서 시작했을 때
/// - 두 손가락 이상일 때
const pullToRefreshScript = '''
(function () {
  if (window.__tfPullToRefresh) return;
  window.__tfPullToRefresh = true;
  var THRESHOLD = $pullToRefreshThreshold, MAX = 110, SIZE = 38;
  var startY = null, dist = 0, busy = false;

  var box = document.createElement('div');
  box.setAttribute('aria-hidden', 'true');
  box.style.cssText = 'position:fixed;top:0;left:50%;width:' + SIZE + 'px;height:' + SIZE +
    'px;margin-left:-' + (SIZE / 2) + 'px;border-radius:50%;background:#fff;' +
    'box-shadow:0 2px 10px rgba(0,0,0,.18);z-index:2147483647;pointer-events:none;' +
    'display:flex;align-items:center;justify-content:center;opacity:0;' +
    'transform:translateY(-' + SIZE + 'px);';
  box.innerHTML = '<svg width="20" height="20" viewBox="0 0 24 24" fill="none" ' +
    'stroke="#9ca3af" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">' +
    '<path d="M21 12a9 9 0 1 1-3-6.7"/><path d="M21 4v5h-5"/></svg>';
  var icon = box.firstChild;
  var style = document.createElement('style');
  style.textContent = '@keyframes tfPtrSpin{to{transform:rotate(360deg)}}';

  function mount() {
    if (!box.isConnected && document.body) {
      document.head.appendChild(style);
      document.body.appendChild(box);
    }
  }
  function atTop() {
    return (window.scrollY || document.documentElement.scrollTop || 0) <= 0;
  }
  function blocked(target) {
    if (document.querySelector('[role="dialog"],[aria-modal="true"]')) return true;
    for (var n = target; n && n !== document.body && n.nodeType === 1; n = n.parentElement) {
      if (n.scrollTop > 0) return true;
      if (getComputedStyle(n).position === 'fixed') return true;
    }
    return false;
  }
  function render(animate) {
    var ready = dist >= THRESHOLD;
    box.style.transition = animate ? 'transform .2s, opacity .2s' : 'none';
    box.style.opacity = String(Math.min(1, dist / 30));
    box.style.transform = 'translateY(' + (dist - SIZE + 8) + 'px)';
    icon.style.transform = 'rotate(' + (dist * 3) + 'deg)';
    icon.setAttribute('stroke', ready ? '#ec4899' : '#9ca3af');
  }
  function hide() {
    dist = 0;
    render(true);
  }

  document.addEventListener('touchstart', function (e) {
    startY = null;
    if (busy || e.touches.length !== 1 || !atTop() || blocked(e.target)) return;
    mount();
    startY = e.touches[0].clientY;
    dist = 0;
  }, { passive: true });

  document.addEventListener('touchmove', function (e) {
    if (startY === null) return;
    var dy = e.touches[0].clientY - startY;
    if (dy <= 0 || e.touches.length !== 1 || !atTop()) {
      startY = null;
      hide();
      return;
    }
    dist = Math.min(MAX, dy * 0.5);
    render(false);
  }, { passive: true });

  function end() {
    if (startY === null) return;
    startY = null;
    if (dist < THRESHOLD) { hide(); return; }
    busy = true;
    dist = THRESHOLD;
    render(true);
    icon.style.transform = '';
    icon.style.animation = 'tfPtrSpin .8s linear infinite';
    try {
      window.$pullToRefreshChannelName.postMessage('refresh');
    } catch (err) {
      location.reload();
    }
  }
  document.addEventListener('touchend', end, { passive: true });
  document.addEventListener('touchcancel', function () {
    if (startY === null) return;
    startY = null;
    hide();
  }, { passive: true });
})();
''';
