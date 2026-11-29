# TrackFollows 스토어 데이터 신고 작업표

최종 상태 확인: 2026-10-01. 대상: `com.hyjoong.trackfollows`의 AdMob 추가 업데이트와 앱이 표시하는 `trackfollows.com` 웹 콘텐츠. Google Play 데이터 보안 8개 유형은 승인된 변경사항 1개로 게시했고, 최근 게시일 2026-09-30 및 공개 앱 목록 반영을 확인했다. 게시 직후 대기 변경사항은 없었다. 이후 광고 포함·광고 ID 사용 답변을 Yes로 저장하고 Android 1.2.5 (37), 8개 언어 설명, 광고 선언의 변경사항 10개를 심사 요청했다. 2026-10-01 승인된 10개 변경사항의 별도 게시를 완료했고, 활성 프로덕션 1.2.5 (37)·178개 국가·Google Play에 제공됨·게시일 10월 1일 오후 11:05를 확인했다. 관리형 게시 ON은 유지했고 게시 준비 목록은 비어 있다. 모든 기기의 공개 스토어 전파나 최종 설치 실행까지 확인한 것은 아니다. 아래 수집 경로와 목적의 판단 근거는 2026-09-27부터의 감사 기록이다. iOS 최신 제출·심사 상태는 [인계 문서](/Users/kimhyunjoong/Documents/flutter/trackfollows/docs/IOS_RELEASE_HANDOFF_20260929.md)를 참조한다.

## 현재 공개 신고와 후속 작업

- **Play 데이터 보안 8개 유형 게시 완료.** 수집 Yes, 전송 중 암호화 Yes, 자체 계정 생성 없음, 외부 계정 로그인 No와 아래 표의 8개 유형을 유지했다. 사용자가 서버 분석·피드백 데이터의 삭제 요청 처리 절차가 없다고 확인해 일반 No로 신고했다. 90일 자동 삭제 선택지는 고르지 않았으며 User IDs/Contacts도 미선택이다.
- **광고 포함·광고 ID 사용 Yes 저장 완료.** 광고 ID 목적은 Analytics, Advertising or marketing, Fraud prevention/security/compliance만 선택했다. 출시 오류 비활성화는 미선택이다. 이 후속 저장은 데이터 보안 게시 완료나 앱 버전 출시와 구분한다.
- **Apple 개인정보 11개 유형 및 24개 언어 메타데이터 작업 완료.** 사용자 승인 후 User ID를 제외하고 11개 유형을 게시·새로고침 확인했다. 상세 분류는 이 문서 끝의 2026-09-30 게시 기록과 [최종 입력표](/Users/kimhyunjoong/Documents/flutter/trackfollows/docs/APPSTORE_PRIVACY_1_2_5_DRAFT.md), 현재 심사는 [iOS 인계 문서](/Users/kimhyunjoong/Documents/flutter/trackfollows/docs/IOS_RELEASE_HANDOFF_20260929.md)를 따른다. Marketing URL 공개는 버전 출시 여부와 구분한다.

개발자가 관리하는 WebView의 수집도 앱 신고에 포함된다. 기기 밖으로 전송되는 사용·오류 이벤트가 있으므로 원본 분석 파일이 로컬에 있다는 이유로 앱 전체를 “수집 없음”으로 신고할 수 없다. 임의 ID가 있다고 익명 처리 예외가 자동 성립하지도 않는다. [Play 기준](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en), [Apple 기준](https://developer.apple.com/app-store/app-privacy-details/)

## 이번 원격 설정 확인

다음은 2026-09-27 콘솔 및 공개 배포 코드 확인 기록이다. GA 이탈 클릭 측정만 사용자 승인 후 OFF로 변경·저장했으며, 편집기를 다시 열어 유지된 값을 확인했다. 이후 계정 확인과 Play 데이터 보안 게시 결과는 각각 날짜가 붙은 후속 기록과 문서 상단을 따른다.

- GA4 속성 `481360170`, 웹 스트림 `10359947671`, 측정 ID `G-DDDV0CZQX8`의 향상된 측정에서 이탈 클릭을 ON(1)에서 OFF(0)로 변경했다. 저장 성공 후 편집기를 다시 열어 이탈 클릭 값 0과 페이지 조회·스크롤·사이트 검색·양식 상호작용·동영상·파일 다운로드 6개의 값 1 유지까지 확인했다. 과거 데이터 삭제나 실제 런타임 네트워크 전송 차단까지 검증한 것은 아니다.
- Google Signals와 사용자 제공 데이터 수집은 미활성 상태다. 상세 위치·기기 데이터 수집은 켜져 있다. 이 사실만으로 GA 또는 앱 전체에 식별자·추적 처리가 없다고 결론 내리지 않는다.
- GA 이벤트 데이터 보관은 2개월, 사용자 데이터 보관은 14개월이며 새 활동 발생 시 사용자 데이터 보관 기간 재설정이 켜져 있다. 이는 GA의 해당 설정 범위이며 PostHog·Discord·Google Forms나 모든 집계 데이터의 삭제 기한을 뜻하지 않는다.
- GTM `GTM-NGLWR7HM`의 게시 버전은 3(2025-03-08)이다. 콘솔에서 확인한 태그명은 Google 기본 태그와 GA4 `file_upload`, `analysis_complete`, `result_share`의 4개이며 Custom HTML 태그는 없다.
- [공개 GTM v3 스크립트](https://www.googletagmanager.com/gtm.js?id=GTM-NGLWR7HM)의 이벤트 매핑은 `file_upload` → `file_type`·`file_size`, `analysis_complete` → 위 두 항목과 `unfollowers_count`·`fans_count`·`total_processed`, `share_result` → `share_method`다. 콘솔 태그명 `result_share`와 공개 스크립트의 이벤트명 `share_result`는 구분해서 기록한다. 계정명·원본 파일명·파일 내용·`user_id` 매핑은 발견하지 못했다. 확인한 현재 배포 후보에는 업로드·분석 완료 이벤트를 발생시키는 `dataLayer.push`도 없고 공유·리뷰·후원 클릭만 남아 있다. 이 맞춤 이벤트의 설정과 실제 발생, GA 자동 외부 링크 측정은 별개다.
- [공개 Google Forms](https://docs.google.com/forms/d/e/1FAIpQLSdvGGRUpRfsdiaE8p5YuJVKKaPX839We43AZeAUQXVLGhKXfg/viewform)를 쿠키·인증 없이 읽었고 제출하지 않았다. 분석 결과·유입 경로·오류 설명·정확도·개선점·만족도·기기 종류·답변용 이메일의 8개 응답 질문이 있다. 수동 이메일과 자유서술 입력은 공개 화면에서 필수 표시가 없는 선택 항목이었다. 이 비로그인 화면에는 자동 이메일 수집 표시, 이름·계정명 질문, 파일 첨부가 없었고 필수 로그인으로 이동하지 않았다. 제출 시 유효성이나 소유자 설정·로그인 상태별 동작은 확인하지 않았다. 제출한 답변과 이메일의 보관·삭제 절차는 별도 확인 중이다.
- 사용자는 서버 분석·피드백 데이터의 삭제 요청 처리 절차가 없다고 확인했다. Play의 해당 질문에 일반 No를 저장하고 데이터 보안 검토 요청에 포함했으며, 90일 자동 삭제를 주장하는 선택지는 고르지 않았다. 로컬 기록 삭제 기능과 서버 데이터 삭제 요청 절차는 구분한다.

## app-ads.txt 공개 접근과 콘솔 결과

- Google Play 공개 앱 페이지의 Website 링크는 `https://trackfollows.com`이다. `https://trackfollows.com/app-ads.txt`는 HTTP 200, `text/plain; charset=utf-8`, 59바이트이며 아래 행과 일치한다: `google.com, pub-2951563150255051, DIRECT, f08c47fec0942fa0`.
- HTTP 주소는 동일 도메인의 HTTPS로 308 이동한 뒤 200을 반환했다. `/robots.txt`는 200이며 `User-Agent: *`, `Allow: /`로 조회를 허용한다.
- `www.trackfollows.com`은 TLS 인증서 호스트명이 일치하지 않는다. 다만 Play 등록 주소는 apex이고 apex 파일은 www로 이동하지 않는다. Google도 www를 제외한 도메인에서 파일을 찾으므로 이 별도 문제를 현재 인증 실패의 원인으로 단정하지 않는다. [Google 도메인 조회 규칙](https://support.google.com/admob/answer/9363762?hl=en)
- AdMob app-ads.txt 탭에는 ‘표시할 데이터 없음’이 나와 최종 크롤링 시각·실제 조회 URL 정보를 확보하지 못했다. 콘솔은 도메인 변경 반영에 최대 7일이 걸릴 수 있다고 안내했다. Android ‘업데이트 확인’을 1회 재시도했지만 같은 정보 불일치 오류가 반환됐다. 이 문구와 공개 응답만으로 Google 캐시·특정 크롤러 차단·계정 심사 중 어느 것이 원인인지 확정할 수 없다.
- 공개 파일 접근과 계정·앱 인증 성공은 별개다. 상세 조회 결과가 생기면 실제 조회 URL·마지막 크롤링 시각·오류를 위 공개 응답과 비교한다. 공개 파일의 내용 변경이나 넓은 WAF 예외가 필요하다는 증거는 아직 없다. [상태 필드](https://support.google.com/admob/answer/9788846?hl=en), [Google 크롤링 진단](https://support.google.com/admob/answer/9679128?hl=en)

## 실제 경로와 근거

| 경로 | 코드·현재 확인된 내용 | 신고에 미치는 영향 / 남은 확인 |
|---|---|---|
| 네이티브 AdMob | [admob_banner.dart:59](/Users/kimhyunjoong/Documents/flutter/trackfollows/lib/ads/admob_banner.dart:59)의 기본 `AdRequest()`. 프로덕션 ID 사용. [main.dart:108](/Users/kimhyunjoong/Documents/flutter/trackfollows/lib/main.dart:108)와 [동의 제어](/Users/kimhyunjoong/Documents/flutter/trackfollows/lib/ads/ad_consent_controller.dart:90)가 UMP 결과로 광고를 허용 | IP 기반 지역, 식별자, 광고/사용 이벤트, 진단 데이터 검토. 기본 요청이라는 이유로 비개인화 전용으로 볼 수 없음 |
| UMP | SDK에 동의 정보 갱신·필요시 양식 표시·privacy options 처리. 앱에서 별도 개인화 동의값 저장 안 함 | 광고 요청 전 동의 처리와 스토어 신고는 별개. UMP 자체의 지역·성능·사용 데이터도 존재 |
| FCM | [firebase_service.dart:29](/Users/kimhyunjoong/Documents/flutter/trackfollows/lib/firebase_service.dart:29): 권한 요청, 허용시 `getToken()`. 자체 서버로 토큰을 보내는 구현은 찾지 못함. Firebase 초기화는 광고 동의보다 먼저 | Google SDK의 설치 ID/토큰 처리를 빠뜨리지 말 것. 알림 권한 거부는 모든 Firebase 수집 중지와 같지 않음. AutoInit 비활성화·삭제 API 호출은 검색에서 발견되지 않음 |
| PostHog 직접 이벤트 | [analysis-telemetry.ts](/Users/kimhyunjoong/Desktop/trackerfollows/lib/analysis-telemetry.ts:118), [journey-telemetry.ts](/Users/kimhyunjoong/Desktop/trackerfollows/lib/journey-telemetry.ts:6): 분석 시작·성공·실패, 처리 시간, 오류 코드, 파일 형식·MIME 허용목록·크기 구간·개수·ZIP 구성 통계, 환경·버전, 가이드/파일선택/결과/복사·공유 성공/피드백 열기 | App interactions, performance/diagnostics, 임의 식별자. 직접 만든 payload에는 파일명·원본 내용·계정명·팔로우 목록·복사 내용·피드백 본문이 없음. 이 제외 범위는 GA/GTM 등 다른 코드까지 보장하지 않음 |
| PostHog 전송·ID | 확인한 운영 기준 후보의 [analysis-telemetry.ts:141](/private/tmp/trackerfollows-admob-privacy/lib/analysis-telemetry.ts:141)·[journey-telemetry.ts](/private/tmp/trackerfollows-admob-privacy/lib/journey-telemetry.ts)는 환경변수의 HTTPS 호스트에 직접 fetch하며 쿠키·referrer를 생략. `distinct_id`, 이벤트 UUID·시각 및 탭별 30분 journey UUID를 사용하고 `$process_person_profile:false`, `$geoip_disable:true` 설정 | 이 후보에는 `lib/telemetry-transport.ts`가 없다. 후속 로컬 transport 변경의 운영 반영은 검증하지 않았으며 신고 근거는 확인한 배포 후보의 직접 fetch다. 30분은 서버 삭제 기한이 아니고 네트워크 IP/UA 처리·로그는 별도. 사용자용 opt-out은 확인한 코드에 없음 |
| Google Analytics / GTM | [layout.tsx:148](/Users/kimhyunjoong/Desktop/trackerfollows/app/[locale]/layout.tsx:148): `GTM-NGLWR7HM`, `G-DDDV0CZQX8`를 별도 사용자 동의 조건 없이 삽입. 위 원격 설정에서 GA 향상된 측정과 GTM 게시 버전 3의 태그 4개 확인 | Google Signals·사용자 제공 데이터 수집은 꺼져 있고 상세 위치·기기 데이터는 켜져 있음. UMP 결과가 웹 Google consent mode로 전달되는 코드는 발견되지 않음. Google Ads 연결·data sharing·최종 이벤트 매개변수는 별도 확인 |
| 외부 프로필 링크 | [unfollower-analyzer.tsx:419](/Users/kimhyunjoong/Desktop/trackerfollows/components/unfollower-analyzer.tsx:419) 등에서 `https://instagram.com/{username}` 링크 생성. GA 원격 설정의 outbound click을 OFF로 저장하고 편집기 재열기로 확인 | 현재 확인한 PostHog/GTM 및 GA 설정에 근거해 User IDs/Contacts는 미선택 유지. 과거 실제 수집·잔존·삭제나 변경 후 모든 런타임 전송을 확인한 것은 아니므로 새로운 외부 전달 경로가 확인되면 재평가. [GA 이벤트 설명](https://support.google.com/analytics/answer/9216061?hl=en) |
| Discord 운영 보고 | [daily-report.mjs:54](/Users/kimhyunjoong/Desktop/trackerfollows/scripts/daily-report.mjs:54)는 PostHog 쿼리를 집계해 보고. [REPORT-OPERATIONS.md:57](/Users/kimhyunjoong/Desktop/trackerfollows/docs/REPORT-OPERATIONS.md:57)는 별도 PostHog 즉시 오류 destination 설정 기록. 팀의 기존 감사에서도 개별 실패 시도 ID·시각·오류·환경·파일 통계 전달 확인 | 집계뿐 아니라 개별 오류 진단도 외부 보관. Discord는 사용자와의 메시지 기능이 아니므로 이 사실만으로 Emails/Text Messages에 체크하지 않음. 수신자 권한·보관·삭제·현재 destination payload는 운영 설정 확인 |
| 카카오 AdFit | [use-web-adfit.ts:17](/Users/kimhyunjoong/Desktop/trackerfollows/components/use-web-adfit.ts:17)이 새 앱 UA에서 광고 자리 미렌더. 그러나 [layout.tsx:104](/Users/kimhyunjoong/Desktop/trackerfollows/app/[locale]/layout.tsx:104)의 외부 SDK script는 여전히 로드 | 새 앱 광고 노출을 숨기는 것과 Kakao 접속/수집 전체 중지는 다름. 구버전 앱·다른 배포 구성의 웹 광고도 신고 범위에서 확인 |
| 파일·히스토리 | 파일을 WebView 내에서 처리하고 [webview_service.dart:339](/Users/kimhyunjoong/Documents/flutter/trackfollows/lib/webview_service.dart:339)에서 분석 결과를 SharedPreferences로 저장. [analysis_history_screen.dart:69](/Users/kimhyunjoong/Documents/flutter/trackfollows/lib/screens/analysis_history_screen.dart:69)에 개별 기록 삭제 | 이 저장 경로 자체는 원본 파일/소셜 관계의 서버 수집 근거가 아님. 로컬 삭제는 PostHog·GA·Discord·Google SDK 데이터 삭제와 다름 |
| 피드백 | [file-analyzer.tsx:651](/Users/kimhyunjoong/Desktop/trackerfollows/components/file-analyzer.tsx:651)의 Google Forms 링크, 직접 이벤트는 `feedback_opened`만 측정. 공개 양식에서 수동 이메일·자유서술 선택 입력 확인 | 제출 이메일과 본문은 Google Forms/운영자에게 전달되므로 로컬 처리에 포함하지 않음. 원격 Forms 보관·삭제와 운영자의 지원 처리는 확인 필요 |

위 웹 자료는 현재 로컬 소스와 팀의 기존 배포 감사에 근거한다. 최종 신고는 현재 프로덕션의 환경변수와 원격 태그/destination 설정까지 합쳐야 한다. 키·토큰·사용자 원본 데이터는 이 문서에 포함하지 않았다.

## Play Data Safety 최종 게시값

아래 8개는 실제 5/5 미리보기에서 확인하고 최종 저장·검토 요청한 뒤, 승인된 값과 다시 대조해 게시 완료한 선택값이다. 최근 게시일 2026-09-30과 공개 앱 목록 반영까지 확인했다. 전체 미리보기에서 선택 수집 표시는 Email address와 Other user-generated content 두 항목뿐이었고, 보안 항목에 전송 중 암호화가 표시됐다. 최초 미리보기에서는 삭제 요청 답변이 비어 있었으나, 이후 사용자 확인에 따라 일반 No로 저장해 최종 검토 요청에 포함했다. 90일 자동 삭제 선택지는 고르지 않았다. `Required`는 필수 수집, `Optional`은 사용자 선택 수집이다. 8개 모두 일시적 처리(`Ephemeral`)는 No로 저장했다. 원본 분석 파일의 로컬 처리와 파일 관련 메타데이터의 외부 전송은 구분했다.

| 데이터 유형 | 수집 | 공유 | 선택성 / 일시적 처리 | 최종 게시 목적 | 근거 / 남은 검토 |
|---|---|---|---|---|---|
| Approximate location | Yes | Yes | Required / No | 수집·공유: Advertising or marketing, Analytics, Fraud prevention/security/compliance | GMA IP 기반 지역과 GA 지역 분석. GPS 권한 유무와 별개 |
| Device or other IDs | Yes | Yes | Required / No | 수집: Advertising or marketing, Analytics, Fraud prevention/security/compliance, App functionality. 공유: 앞의 세 목적만 | 수집의 App functionality는 FCM 근거이며 공유 목적에는 추가하지 않음 |
| App interactions | Yes | Yes | Required / No | 수집·공유: Advertising or marketing, Analytics, Fraud prevention/security/compliance | SDK 광고·사용 이벤트 및 앱/WebView 상호작용 |
| Diagnostics | Yes | Yes | Required / No | 수집·공유: Advertising or marketing, Analytics, Fraud prevention/security/compliance | GMA 공식 자동 수집·공유 안내와 오류·환경·처리 통계 |
| Crash logs | Yes | Yes | Required / No | 수집·공유: Analytics만 | GMA 진단 자동 수집·공유, Android 충돌 보고 설명, 일반 AdMob의 독립 컨트롤러 역할을 결합해 수집·공유 Yes 유지 권고. 정확한 24.1.0 crash별 Shared 행을 직접 확인한 것은 아님 |
| Email address | Yes | No | Optional / No | Developer communications | 공개 Forms의 선택 이메일로 답변을 보내는 용도. App functionality로 저장하지 않음 |
| Other user-generated content | Yes | No | Optional / No | Analytics | 공개 Forms의 자발적인 개선점·오류 등 의견 분석 |
| Files and docs | Yes | No | Required / No | Analytics | PostHog가 보내는 확장자·MIME·파일 개수·크기 구간·ZIP 구조 정보. 원본 파일·내용·파일명 전송으로 해석하지 않음 |

`Files and docs`는 파일 자체뿐 아니라 파일 관련 정보도 포함하는 Play 정의를 적용했다. [공식 데이터 유형 정의](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en), [PostHog 분석 이벤트 구현](/Users/kimhyunjoong/Desktop/trackerfollows/lib/analysis-telemetry.ts:146)

전송 중 암호화는 Yes로 최종 저장하고 검토 요청했다. 근거는 실제 프로덕션 후보의 정적 HTTPS 전송 경로, Google SDK의 TLS/HTTPS 설명, 게시된 GTM의 Custom HTML 부재와 Google/GA 태그 구성이다. Android의 `usesCleartextTraffic=true`는 허용 설정이며 실제 평문 전송 확인과는 다르다. 이 선택을 모든 향후 원격 태그·사용자 임의 탐색의 전송까지 검증했다는 뜻으로 확대하지 않는다.

입력 중 이메일에 App functionality를 쓰는 저장은 자동 승인 검토에서 거부됐고, 실제 답변용 이메일 목적에 맞는 Developer communications로 정정한 뒤 저장했다. Diagnostics의 광고·부정 방지 공유 목적도 최초 검토에서 거부됐으나 Google 공식 문서의 ‘Data collected and shared automatically’ 근거를 확인한 뒤 같은 값을 임시 저장했다. 현재 남아 있는 자동 승인 차단은 없다. [GMA 공식 수집·공유 안내](https://developers.google.com/admob/android/privacy/play-data-disclosure)

### 추가 분류 검토 결과

| 항목 | 현재 판단 / 남은 확인 |
|---|---|
| Other app performance data | 별도 선택 보류. 확인된 처리 시간·지연·배터리·프레임률 등은 Play Diagnostics로 분류. iOS Performance Data 분류를 그대로 옮기지 않음 |
| User IDs / Contacts | 현재 확인된 활성 경로에는 선택 근거가 없어 미선택 유지. 계정명·관계는 기기 안에서 처리하고 PostHog/GTM에 해당 매핑이 없으며 GA outbound·Signals·사용자 제공 데이터 수집은 OFF. 임의 기기/브라우저 식별자는 Device or other IDs, 피드백 이메일은 Email address로 별도 신고. 과거 outbound ON 때의 수집 가능성은 실제 수집·잔존·삭제의 증거가 아니며, 추후 서버 간 전달 등 새로운 경로가 확인되면 재평가 |
| Photos and videos / 원본 파일 | 원본 분석 경로에서 기기 밖 전송을 발견하지 못함. 위 Files and docs 선택은 파일 메타데이터 근거 |
| Web browsing / In-app search history | 앱 내 page_view와 운영자 소유 화면은 우선 App interactions로 구분. 다른 탐색·검색 수집 여부는 실제 GA/GTM 설정·동작에 따라 판단 |
| 삭제 요청 가능 | 사용자 확인 결과 서버 분석·피드백 데이터의 삭제 요청 절차 없음. Play의 일반 No 저장 완료를 확인하고 최종 데이터 보안 검토 요청에 포함했다. 90일 자동 삭제 옵션은 선택하지 않음 |

특정 지역의 UMP 표시·개인화 거부만으로 전체 수집이 선택적이거나 일시적이라고 신고하지 않는다. 서비스 제공자 공유 예외도 계약과 실제 처리에 따라 판단하며 AdMob에 자동 적용하지 않는다. [Play 작성 기준](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en)

실제 업로드한 AAB 37의 `dependencies.pb`에서 Android **GMA 24.1.0 / UMP 3.2.0 / Firebase BoM 33.11.0 / Messaging 24.1.1 / Installations 18.0.0**을 확인했다. Firebase Analytics·Crashlytics·Performance SDK는 포함되어 있지 않다. WebView의 GA 수집과 Firebase Analytics SDK의 포함 여부는 별개다.

광고 관련 기본 근거: Google은 Android Mobile Ads SDK의 IP·사용 상호작용·진단·기기/계정 식별자를 광고·분석·부정 방지에 수집/공유한다고 설명하며 TLS 전송을 명시한다. 따라서 Approximate location, Device or other IDs, App interactions, Diagnostics의 수집·공유 Yes에 근거가 있다. 다만 현재 웹 가이드는 **25.5.0** 기준이므로 실제 **24.1.0**의 모든 세부 처리를 확정하는 자료는 아니다. [Google 공식 Android 신고 안내](https://developers.google.com/admob/android/privacy/play-data-disclosure)

Crash logs의 수집·공유 Yes와 Analytics 목적은 유지하는 것으로 검토했다. Google의 Android SDK 설정 설명은 디버깅·분석용 충돌 보고 수집과 비활성화 방법을 명시한다. 실제 24.1.0 라이브러리에도 해당 설정·예외 처리기가 있고 앱에는 비활성화 설정이 없다. GMA 공식 안내의 진단 데이터 자동 수집·공유 설명에 더해, Google은 일반 AdMob을 독립 컨트롤러 서비스로 분류한다. Secure Signals와 서버 측 impression-level ad revenue 등 별도 처리자 예외를 기본 AdMob 요청 전체에 적용하지 않는다. 따라서 FCM의 ‘개발자를 대신하는 서비스 제공자’ 예외를 일반 AdMob 충돌 보고에 확대할 근거는 없다. [Google 충돌 보고 설정](https://developers.google.com/admob/unity/global-settings#disable_crash_reporting), [광고 서비스 처리 역할](https://business.safety.google/adsservices/), [컨트롤러 약관 §4.1](https://business.safety.google/adscontrollerterms/)

이 결론은 공식 데이터 범주와 현재 처리 역할을 결합한 판단이다. 정확한 24.1.0의 crash별 Shared 표나 실제 충돌 payload를 직접 확인했다는 뜻은 아니며, 해당 한계를 남기되 현재 신고의 미해결 차단 요인으로 취급하지 않는다. 광고·부정 방지 목적은 추가하지 않고 Analytics만 유지한다. Crashlytics가 없다는 이유로 GMA의 충돌 보고 수집을 제외하지 않는다.

위 GMA 수집 항목은 모든 사용자가 수집 자체를 피할 수 있는 검증된 선택권이 없고 일시적 메모리 처리만 한다는 증거도 없어 Required / Ephemeral No로 최종 저장하고 검토 요청했다. UMP 개인화 거부·알림 거부와 전체 수집 중단은 구분한다. [Play 분류 기준](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en)

FCM은 Firebase Installations에 의존한다. 실제 앱은 알림 토큰을 자체 서버에 올리지 않지만 SDK의 설치 식별자는 별도 수집이다. 기본 FCM/FIS 처리가 개발자를 대신하는 범위에는 서비스 제공자 공유 예외를 적용할 근거가 있지만 ID 수집 신고는 남는다. 외부 연결·별도 활용은 다시 판단하고, AdMob에 같은 예외를 일괄 적용하지 않는다. Firebase는 HTTPS 전송을 설명한다. 이번 암호화 Yes 초안에는 추가로 확인한 프로덕션 후보의 HTTPS 경로와 게시 GTM 구성을 함께 근거로 사용했다. [Firebase Android 신고 안내](https://firebase.google.com/docs/android/play-data-disclosure#cloud-messaging), [Firebase 설치 식별자](https://firebase.google.com/docs/projects/manage-installations), [Firebase 처리 관계](https://firebase.google.com/support/privacy)

## Apple App Privacy: 설치된 SDK의 정확한 명세

아래는 최신 문서의 일반 설명이 아니라 실제 `ios/Pods`에 설치된 **GMA 12.2.0 / UMP 3.1.0 / Firebase 11.10.0**의 `PrivacyInfo.xcprivacy`를 plist로 읽은 값이다. 최종 앱 신고는 SDK 명세와 앱/웹의 실제 동작을 합쳐야 한다. 광고 ID를 못 읽는다는 이유로 Device ID가 사라지는 것도 아니다. [Google iOS 안내](https://developers.google.com/admob/ios/privacy/data-disclosure), [Firebase iOS 안내](https://firebase.google.com/docs/ios/app-store-data-collection)

표 약어: TPA=Third-Party Advertising, DA=Developer’s Advertising or Marketing, A=Analytics, F=App Functionality. **L/T는 SDK 명세 값이며 앱 전체의 최종 Linked/Tracking 답변과 자동으로 같지 않다.**

| Apple 유형 | GMA: Linked / Tracking / purposes | 다른 실제 SDK·직접 경로 | 현재 콘솔 조치 |
|---|---|---|---|
| **Device ID** | **true / true / TPA·DA·A** | FCM: false/false/F; 웹 분석 식별자 별도 | 누락 보완. 실제 cross-app tracking 결정과 ATT 흐름을 먼저 정합화 |
| **Coarse Location** | **true / false / TPA·DA·A** | UMP: false/false/F; GA 지역 정보 | 누락 보완. 정확한 위치 권한과 별개 |
| Product Interaction | true / false / TPA·DA·A | UMP:false/false/F; PostHog·GA:A | 기존 TPA/A와 비교하고 F 목적 추가 근거 존재 |
| Advertising Data | true / false / TPA·DA·A | 실제 광고 노출·반응 데이터 | 기존 신고 있음. 실제 SDK/광고 설정에 맞춰 목적 확인 |
| Crash Data | false / false / A | SDK 자체 로그. 앱 Crashlytics 없음 | 기존 linked·TPA를 그대로 두거나 제거하지 말고 앱 전체 경로와 대조 |
| Performance Data | false / false / TPA·DA·A | UMP:false/false/F; 분석 duration:A | 기존 linked 여부 재검토; F 목적도 고려 |
| Other Diagnostic Data | false / false / TPA·DA·A | FCM:false/false/F; Installations·GoogleDataTransport:false/false/A; PostHog/Discord 오류:A·운영 F | 기존 linked 여부와 용도 재검토 |
| **Other Data Types** | 명세 없음 | **FCM:false/false/A** | 현재 7개 목록에 없음. 추가 검토 근거가 실제 설치 명세에 존재 |
| User ID | 명세 없음 | 원격 GA/GTM 및 feedback 수집의 사용자/계정 연결 여부 미확인 | 기존 linked A/F를 소스만으로 정당화하거나 삭제할 수 없음 |
| Email Address / Customer Support / Other User Content | 명세 없음 | 공개 Google Forms에서 선택 이메일·자유서술 입력 확인. 지원 절차·저장 설정은 별도 확인 | 기존 Email의 Other Purposes가 실제 목적과 맞는지 확인. 고객 지원이면 F 후보. 실제 계정/기기 연결 여부와 수집 예외 적용은 별도 판단 |

GMA 명세의 DA 목적은 공급 SDK가 선언한 범위다. 이 앱이 직접 리마케팅/캠페인을 운영한다는 코드 근거는 찾지 못했다. 실제 AdMob/GA 연결·공급자 처리를 확인한 뒤 목적을 확정한다. SDK가 사용하는 목적을 무시해서도 안 되고 사용하지 않는 제품 기능을 임의로 추가해서도 안 된다.

정확한 명세 경로:

- [GoogleMobileAds arm64 명세](/Users/kimhyunjoong/Documents/flutter/trackfollows/ios/Pods/Google-Mobile-Ads-SDK/Frameworks/GoogleMobileAdsFramework/GoogleMobileAds.xcframework/ios-arm64/GoogleMobileAds.framework/PrivacyInfo.xcprivacy)
- [UMP arm64 명세](/Users/kimhyunjoong/Documents/flutter/trackfollows/ios/Pods/GoogleUserMessagingPlatform/Frameworks/Release/UserMessagingPlatform.xcframework/ios-arm64/UserMessagingPlatform.framework/PrivacyInfo.xcprivacy)
- [FirebaseMessaging 명세](/Users/kimhyunjoong/Documents/flutter/trackfollows/ios/Pods/FirebaseMessaging/FirebaseMessaging/Sources/Resources/PrivacyInfo.xcprivacy)
- [FirebaseInstallations 명세](/Users/kimhyunjoong/Documents/flutter/trackfollows/ios/Pods/FirebaseInstallations/FirebaseInstallations/Source/Library/Resources/PrivacyInfo.xcprivacy)
- [GoogleDataTransport 명세](/Users/kimhyunjoong/Documents/flutter/trackfollows/ios/Pods/GoogleDataTransport/GoogleDataTransport/Resources/PrivacyInfo.xcprivacy)
- [버전 잠금 파일](/Users/kimhyunjoong/Documents/flutter/trackfollows/ios/Podfile.lock:36)

Apple의 Linked는 로그인 계정뿐 아니라 기기 등을 통한 연결도 포함한다. 자체 PostHog 이벤트의 단기 임의 ID·GeoIP off는 연계를 줄이는 근거지만 공급자 로그 및 다른 분석 데이터와 재연결되는지까지 확인해야 최종 unlinked라고 답할 수 있다. Tracking은 타사 데이터와 결합한 타겟 광고/광고 측정 등을 뜻한다. **웹 추적도 포함되며 UMP 거부·ATT API 미사용은 추적 없음의 증거가 아니다.** [Apple 정의](https://developer.apple.com/app-store/app-privacy-details/)

현재 native 검색에서는 `NSUserTrackingUsageDescription`, `requestTrackingAuthorization`, 앱 추적 투명성 플러그인을 발견하지 못했다. GMA 명세는 Device ID에 Tracking=true를 선언한다. 이 불일치는 다음 중 실제 제품 방침으로 해결해야 한다: 실제 추적 기능을 쓰면 허용 전에는 추적하지 않는 ATT 경로를 구현·검증하거나, 공급자/웹 설정까지 비추적 동작을 확인하고 해당 실동작을 신고한다. 단순히 콘솔만 “추적 안 함”으로 바꾸지 않는다.

## 운영자/콘솔에서만 확정할 수 있는 답변

| 확인할 설정/정책 | 필요한 구체적 증거 | 현재 판단 |
|---|---|---|
| AdMob 추적·개인화·파트너 | 실제 UMP 게시 메시지/지역, 광고 파트너·mediation 설정, restricted/limited/non-personalized 동작, iOS ATT 허용 전 요청의 데이터 처리 | 코드의 기본 AdRequest만으로 확정 불가 |
| GA/GTM 실제 수집 | 속성 481360170 / 스트림 10359947671의 outbound OFF 저장·재확인 완료, 나머지 향상된 측정 6개 ON 유지. Signals·사용자 제공 데이터 OFF, 상세 위치·기기 ON. GTM 게시 v3 태그 4개 확인 | Google Ads 연결·data sharing·consent mode·실제 이벤트 매개변수는 추가 확인. Custom HTML 없음만으로 타사 수집 없음이라고 판단하지 않음 |
| 프로필 URL의 사용자명 | Instagram 프로필 링크 생성은 유지. GA outbound OFF 저장·재확인, Signals·사용자 제공 데이터 수집 OFF, PostHog/GTM의 계정명·관계 매핑 없음 | 현재 확인된 활성 경로를 기준으로 User IDs/Contacts 미선택 유지. 과거 수집 가능성만으로 실제 수집·잔존을 단정하지 않고 OFF를 과거 데이터 삭제로 해석하지 않음. 새로운 서버 간 전달 등이 확인되면 재평가 |
| PostHog 보관·삭제·IP | 프로젝트 실제 retention, IP 처리/로그, destination 필드, 운영자 재연결 여부, 삭제 처리 방법 | 30분 세션 만료/30초 재시도 큐는 서버 retention 답변이 아님 |
| Discord 운영 데이터 | 현재 destination payload, 채널 권한, 개별 오류와 집계 보고 보관 기한, 삭제 담당자·백업/감사 로그 | 개별 오류도 존재. 무기한/즉시 삭제 등 기한을 코드에서 만들지 않음 |
| FCM 실제 옵션 | AutoInit, 메시지 종류, topic 구독, Firebase/GA·BigQuery 연결 및 delivery metrics export | 기본 초기화 확인. 모든 ID가 알림 권한 허용 때만 수집된다고 답할 수 없음 |
| 피드백/이메일 | 공개 양식의 수동 이메일·자유서술 선택 입력 확인. Forms 응답 저장·운영자의 지원 메일 보관 및 삭제 절차 확인 필요 | 이메일/본문 수집 경로 확인. 자동수집·사용자/계정 연결·보관 기한은 확인한 범위를 넘어 단정하지 않음 |
| “삭제 요청 가능” | 사용자가 서버 분석·피드백 데이터의 삭제 요청 절차가 없다고 확인 | 일반 No 저장 완료 후 검토 요청에 포함. 90일 자동 삭제 옵션과 구분하며 로컬 기록 삭제를 서버 삭제 요청 경로로 보지 않음 |
| “전송 중 암호화” | 실제 프로덕션 후보 정적 HTTPS 경로, GMA/Firebase TLS/HTTPS 설명, 게시 GTM의 Google/GA 태그와 Custom HTML 부재를 확인 | Yes로 최종 저장·검토 요청. cleartext 허용 설정과 실제 전송을 구분하며 향후 원격 태그·전송 경로 변경 시 재검토 |
| 처리자 예외/해외 처리 | PostHog/Google/Discord 실제 약관·계약·수신자 목적·리전 | 외부 회사라는 이유만으로 전부 Shared도, 서비스 제공자라는 이름만으로 전부 예외도 금지 |

GA는 IP로 지역 정보를 도출하며, 원격 광고 연결/지역 설정에 따라 처리도 달라진다. “raw IP를 저장하지 않는다”는 설명만으로 Coarse Location이 없어지지 않는다. [GA 지역 수집](https://support.google.com/analytics/answer/11598602?hl=en), [GA 광고 연결/IP 설명](https://support.google.com/analytics/answer/16871531?hl=en)

## 콘솔 작업 순서

1. 검토 요청한 8개 유형을 기준으로 Crash logs 수집·공유 Yes/Analytics, User IDs/Contacts 미선택, 삭제 요청 일반 No를 유지한다. 근거 범위가 달라지거나 새 전송 경로가 확인되면 신고를 재평가한다. 현재 저장·제출 단계와 최종 게시 상태는 구분한다.
2. Apple의 최종 11개 유형 게시와 User ID 제거는 완료됐다. 최신 분류는 아래 2026-09-30 01:04 기록을 기준으로 유지한다.
3. 원격 광고/분석 설정, tracking 방침, retention/deletion, feedback 필드를 확인해 미확정 칸을 채운다. 미확정 값을 임의로 No·Optional·unlinked·ephemeral로 저장하지 않는다.
4. Play 데이터 보안 1건은 승인 후 게시했고 공개 반영도 확인했다. Android 버전 37을 포함한 변경사항 10개도 이후 승인되어 관리형 게시의 별도 게시까지 완료했다. 데이터 보안 게시와 앱 버전 게시의 근거·시점은 구분하고 최종 상태는 아래 2026-10-01 게시 완료 기록을 따른다.

## 2026-09-30 계정 설정 읽기 전용 확인

다음은 root가 Chrome의 실제 계정 UI에서 확인한 값이다. 이번 확인에서는 계정 설정이나 개인정보 신고를 변경하지 않았다. 이전 섹션의 미확정 항목 중 아래에 명시한 범위만 확인된 것으로 갱신한다.

- **GA 속성 481360170:** Google Ads·AdMob·AdSense 제품 연결 목록은 각각 로딩 완료 후 0개였다. Google Signals는 OFF(사용 설정 버튼 표시), 사용자 제공 데이터 수집은 OFF였다. 광고 개인 최적화는 307/307개 지역에서 허용되어 있었다.
- **GA 데이터 공유:** Google 제품 및 서비스는 OFF, 집계된 익명 모델링·기술 지원·비즈니스 추천은 ON이었다. 제품 연결이 없다는 사실만으로 모든 광고 관련 데이터 처리나 추적이 없다고 판단하지 않는다.
- **GTM-NGLWR7HM:** 2025-03-08 게시 v3가 현재 버전이다. Google/GA 태그 4개, 트리거 3개, Custom HTML 태그 없음. 기본 Google 태그 G-DDDV0CZQX8은 Initialization - All Pages에서 실행된다. 추가 동의 설정은 이번 UI 확인에서 노출되지 않아 확인하지 못했다. 확인 실패는 동의 설정 부재의 증거가 아니다.
- **AdMob iOS 앱:** 애널리틱스 연결 OFF, 사용자 인사이트 설문 OFF, 게시자 퍼스트 파티 ID ON. 미디에이션에는 AdMob 기본 항목만 있고 다른 그룹은 없었다.
- **AdMob 광고 네트워크:** 승인된 구매자 407개, 기본 자동 설정으로 표시됐다. 목록 첫 페이지에서 데이터 수집 허용 상태를 확인했으며, 모든 구매자의 개별 설정을 확인한 것은 아니다.
- **UMP:** 유럽 규정에는 활성 메시지 1개가 있었다. 미국 주 규정과 IDFA 설명 화면에는 새 메시지 만들기가 표시됐고, 활성 메시지는 관찰되지 않았다. 이 화면 상태만으로 SDK의 모든 런타임 동작을 확정하지 않는다.
- **미해결 OS별 판단:** 아카이브의 최소 지원 버전은 iOS 13.0이다. personal_repo_patterns가 iOS 13에서의 정확한 기본 IDFA 동작을 검토 중이다. ATT가 적용되는 이후 OS와 iOS 13의 식별자 접근 조건을 구분해 검토해야 하며, 아직 앱 전체의 Tracking Yes/No를 결론 내리지 않았다. 게시자 퍼스트 파티 ID나 SDK 명세 하나만으로도 최종 추적 여부를 단정하지 않는다.
- **UMP 게시 메시지 추가 확인:** `TrackFollows 광고 개인정보 동의`는 2026-09-27 게시됐고 영어와 추가 8개 언어를 사용한다. 앱 선택 화면에서 Android `com.hyjoong.trackfollows`와 iOS `6747464895`가 모두 선택되어 있었으며 두 앱의 정책 URL은 `https://trackfollows.com/en/privacy`였다. 확인 후 취소로 닫았고 설정을 변경하지 않았다.

## 2026-09-30 00:58 KST Apple 최종 분류 및 부분 게시 상태

이 섹션은 위 과거 미확정 기록을 현재 확인 범위에서 보완한다. 전체 입력표와 정확한 게시 상태는 [APPSTORE_PRIVACY_1_2_5_DRAFT.md](/Users/kimhyunjoong/Documents/flutter/trackfollows/docs/APPSTORE_PRIVACY_1_2_5_DRAFT.md)에 기록했다.

- 실제 공개 폼 재확인: Google 계정/이메일은 응답에 포함되지 않는다고 표시됨. 분석 성공/부분/오류, 유입 경로, 오류 설명, 정확도, 개선점/새 기능, 만족도, 오류가 난 모바일 기기 모델, 선택 답변 이메일을 요청한다. 읽기만 했고 제출하지 않았다.
- 최종 권고: User ID 제외. Device ID TA/DA/A/F, Linked Yes, Tracking Yes(지원하는 iOS 13 기본 광고 식별자 경로 포함); Coarse Location 및 Product Interaction TA/DA/A/F, Yes/No; Advertising Data TA/DA/A, Yes/No; Crash A, No/No; Performance TA/DA/A/F, No/No; Other Diagnostic TA/DA/A/F, Yes/No; Other Data A, No/No; Email F, Yes/No; Customer Support F/A, Yes/No; Other User Content A, Yes/No.
- Other Diagnostic의 Linked Yes는 추측한 영구 기기 식별자가 아니라 같은 실제 피드백 제출에 오류·기기 모델·선택 이메일이 함께 들어가는 경로의 근거다. Crash/Performance는 설치 SDK의 Unlinked 명세 및 현재 자체 전송 경로의 식별 제한에 따라 No로 권고한다. 모르는 서버 처리가 존재할 가능성만으로 Yes를 주장하지 않는다.
- **실제 완료:** User ID 제거를 Publish and Continue로 게시했다. Other Data Types는 A/Unlinked/Not Tracking, Coarse Location은 TA/DA/A/F/Linked/Not Tracking으로 게시했다. 선택된 라디오/체크박스 및 게시 시각 갱신을 확인했다.
- **현재 11개 유형은 전부 게시된 상태가 아니다.** UI의 미구성 경고에는 고객 지원, 기타 사용자 콘텐츠, 기기 ID 3개가 남는다. 기존 Email/Product/Advertising/Crash/Performance/Other Diagnostic 6개는 변경하지 않았다.
- **자동 승인 검토가 중단시킨 작업:** 고객 지원(F/A, Linked Yes, Tracking No)과 기타 사용자 콘텐츠(A, Linked Yes, Tracking No)의 공개 게시. 정확한 값에 대한 사용자 승인이 부족하고 목적·연결 주장이 미검증이라는 사유였다. 공개 신고 오류의 평판·준수 영향을 이유로 거부했으며, 우회하거나 다른 경로로 재시도하지 않았다. 표의 나머지 정확한 공개 변경에 대한 사용자 승인을 받은 뒤 이어가야 한다.
- 계정 권한·자격증명·광고 설정·배포 소스는 이 개인정보 작업에서 바꾸지 않았다. Chrome privacy 탭은 활성 모달 없는 개요 화면으로 인계했다. 앱 바이너리 업로드/심사 제출과 개인정보 부분 게시를 혼동하지 않는다.

## 2026-09-30 01:04 KST Apple 개인정보 11개 유형 게시 완료

이 최신 기록이 위 00:58의 부분 게시/승인 대기 상태를 대체한다.

- 사용자가 목적·Linked·Tracking을 모두 명시한 최종 11행 표와 App Store 공개 목적을 확인한 뒤 **“표대로 공개하고 심사 진행”**으로 승인했다. 이전 자동 승인 검토 거부 후에는 게시를 중단했으며, 이 구체적인 새 승인을 받은 후 재개했다. 승인 후 추가 거부는 발생하지 않았다.
- **11개 유형 전부 설정·게시 완료.** User ID 제외. Device ID TA/DA/A/F, Yes/Yes; Coarse Location 및 Product Interaction TA/DA/A/F, Yes/No; Advertising Data TA/DA/A, Yes/No; Crash A, No/No; Performance TA/DA/A/F, No/No; Other Diagnostic TA/DA/A/F, Yes/No; Other Data A, No/No; Email F, Yes/No; Customer Support F/A, Yes/No; Other User Content A, Yes/No. Yes/No 순서는 Linked/Tracking이다.
- 각 마법사에서 목적 체크박스와 Linked/Tracking 선택을 확인하고 Publish했다. 이메일 게시 응답 대기에서 일시적인 타임아웃이 있었지만 재게시하지 않고 개요를 읽어 App Functionality/Linked 반영과 게시 시각 갱신을 확인했다.
- 마지막 새로고침 후 11개 유형 목록, 각 목적, 기기 ID만 추적 사용 표시, Crash/Performance/Other Data의 Unlinked 상태, 나머지 8개의 Linked 상태를 확인했다. User ID는 없고 미구성 데이터 경고와 활성 모달도 없다.
- [최종 입력 및 근거 문서](/Users/kimhyunjoong/Documents/flutter/trackfollows/docs/APPSTORE_PRIVACY_1_2_5_DRAFT.md)를 실제 게시 완료 상태로 갱신했다. 파일명에는 DRAFT가 남지만 내용은 게시 기록이다. 앱 바이너리 심사 제출 완료를 뜻하지 않는다.
- Chrome browser ID `1`, privacy tab `1876587332`를 개요 화면에서 root에게 인계했다. 사용자 시크릿 창에는 조작하지 않았고, 특정 ASC 탭만 브라우저 확장 API로 제어했다.


## 2026-10-01 Play 데이터 보안 게시 및 광고 신고 확인

- 기존 8개 유형의 수집·공유·목적·선택성 값을 다시 확인한 뒤, 승인된 데이터 보안 변경사항 1개의 게시 버튼과 확인을 완료했다. Play 게시 개요의 최근 게시일은 2026-09-30으로 표시됐고, 게시 직후 대기 변경사항이 없었다. 공개 앱 목록에서도 데이터 보안 신고 반영을 확인했다. 이 결과가 위 과거 검토 요청/승인 대기 기록을 대체한다.
- 광고 포함 답변을 기존 No에서 Yes로 저장했다. 광고 ID 사용 답변도 No에서 Yes로 저장했으며 목적은 Analytics, Advertising or marketing, Fraud prevention/security/compliance 세 항목만 선택했다. 광고 ID 관련 출시 오류를 비활성화하는 항목은 체크하지 않았다.
- 기존 업로드 AAB 1.2.5 (37)을 프로덕션 라이브러리에서 선택하고 8개 언어 출시 노트를 복사했다. 178개 국가 전체·100% 배포 설정으로 저장을 진행했으며 검토 화면은 출시 준비됨, 오류 없음, 지원 중단 기기 0대로 표시됐다. 이 준비 단계 이후 8개 언어 설명 저장과 변경사항 10개 심사 요청을 완료했다. 최종 상태는 아래 요청 접수 기록을 따른다.
- AAB 원본·서명·운영 광고 ID·현재 Dart 소스와의 일치는 [AdMob 검증 문서](/Users/kimhyunjoong/Documents/flutter/trackfollows/docs/ADMOB_TESTING.md)의 2026-10-01 결과를 따른다. 데이터 보안 게시나 출시 준비됨 표시는 최종 release 앱의 실행 검증을 대신하지 않는다. Play 설치 release 37의 첫 실행/분석과 실제 EEA 동의·거부·개인정보 옵션 재열기는 아직 미검증이다.


## 2026-10-01 스토어 설명 정정 및 심사 요청 접수

- `ko-KR`, `de-DE`, `es-419`, `en-US`, `ja-JP`, `zh-CN`, `zh-HK`, `fr-FR` 설명을 저장하고 성공 알림을 확인했다. 기존 모든 분석 로컬 처리/서버 저장 없음 문구를 Instagram 팔로워·팔로잉 파일의 로컬 분석과 선택 원본 파일 미업로드로 구체화했다. 한국어에는 원본 파일·목록 서버 미저장과 광고·이용 분석 등의 개인정보처리방침 참조도 명시했다. 제목·짧은 설명·기존 광고 포함 고지·이미지는 유지했다.
- 프로덕션 `1.2.5 (37)` 1건, 8개 언어 설명, 광고 선언 1건의 변경사항 10개 제출 및 확인 창 전송을 완료했다. 게시 개요는 검토 중인 변경사항으로 바뀌었다. 광고 ID 사용 Yes와 세 목적은 제출 내용의 별도 참고로 확인했다.
- 요청 당시 상태는 심사 요청 접수/Google 자동 사전검사 중이었고 최대 14분 안내 및 검사 성공 즉시 검토로 전송된다는 문구를 확인했다. 이후 승인·게시 결과는 아래 최종 기록에 있다. 프로덕션 release ID `18`, 경로 `tracks/4697451165973592163/releases/18/review`, 178개 국가·100% 배포 설정으로 준비했다.
- 요청 당시 관리형 게시 ON, 공개 버전은 `1.2.4 (36)`이었다. 이후 별도 게시를 완료해 활성 프로덕션은 `1.2.5 (37)`로 확인됐다. 데이터 보안 8개 유형의 기존 게시와 새 바이너리·설명·광고 선언의 게시 시점은 구분한다. 실제 EEA 선택 흐름 및 Play 설치 release 37 실행 검증은 아직 미완료다.


## 2026-10-01 승인된 변경사항 10개 게시 완료

- 승인 알림과 게시할 10개 변경사항(프로덕션 1.2.5 (37), 8개 언어 설명, 광고 선언)을 확인한 뒤 게시 버튼 및 변경사항 출시 확인을 완료했다. 게시 준비 목록이 비었고 최근 게시일 2026-10-01과 앱 업데이트 게시 완료 알림을 확인했다.
- 활성 프로덕션은 `1.2.5 (37)-AdMob integration`, 대상 178개 국가다. 출시 탭은 Google Play에 제공됨, 버전 코드 1개, 게시일 10월 1일 오후 11:05를 명시했다. release ID `18`은 유지됐다.
- 관리형 게시 ON에서 승인 후 필요한 별도 게시를 완료했다. 이전 전체 출시 100% 설정을 유지해 게시했지만 최종 화면에서 비율이 별도로 표시되지는 않았으므로 새로운 비율 검증으로 기록하지 않는다. 앞선 사전검사/심사 대기/게시 전 기록은 이 결과로 갱신한다.
- 원본 파일의 로컬 분석·미업로드로 한정한 8개 언어 설명과 광고 포함 선언이 이번 게시 묶음에 포함됐다. 기존 데이터 보안 8개 유형 게시와 광고 ID Yes/세 목적 저장 기록도 유지한다.
- 스토어 전파는 확인 창 안내상 보통 1시간 이내의 추가 시간이 걸릴 수 있다. 모든 사용자의 스토어 반영, 최종 Play 설치 release 37 실행, 실제 EEA 동의·거부·개인정보 옵션 재열기는 확인하지 않았다. 게시 성공을 이 테스트들의 통과로 확대하지 않는다.
