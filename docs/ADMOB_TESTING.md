# TrackFollows AdMob 연결 및 테스트

대상 저장소: `https://github.com/hyjoong/instagramUnfollowers`
로컬 경로: `/Users/kimhyunjoong/Documents/flutter/trackfollows`

2026-10-01 최종 확인: 승인된 Android `1.2.5 (37)` 프로덕션 릴리스, 8개 언어 스토어 설명, 광고 선언의 변경사항 10개를 게시했다. Play Console의 활성 프로덕션 버전은 `1.2.5 (37)-AdMob integration`, 대상은 178개 국가이며 출시 탭에 Google Play에 제공됨과 게시일 10월 1일 오후 11:05가 표시됐다. 관리형 게시 ON 상태에서 승인 후 필요한 별도 게시를 완료한 것이다. Play 데이터 보안 8개 유형은 별도로 이미 게시·공개 반영됐고 광고 포함 및 광고 ID 사용은 Yes다. 모든 기기의 스토어 전파와 최종 Play 설치 release 37의 실행, 실제 EEA 동의·거부·개인정보 옵션 재열기는 확인하지 않았다. iOS 현재 심사 상태는 [인계 문서](/Users/kimhyunjoong/Documents/flutter/trackfollows/docs/IOS_RELEASE_HANDOFF_20260929.md)를 따른다.

## 실행 모드

| 실행 | 광고 |
| --- | --- |
| 일반 debug/profile | AdMob 꺼짐, 기존 웹 광고 동작 유지 |
| debug/profile + `ADMOB_TEST_MODE=true` | Google 샘플 배너만 사용 |
| 일반 release | 운영 광고 단위 사용, UMP가 광고 요청을 허용한 뒤 시작 |
| release + `ADMOB_ENABLED=false` | AdMob 꺼짐, 기존 웹 광고 동작 유지 |
| release + `ADMOB_TEST_MODE=true` | 광고 비활성화. 독립 테스트 진입점은 실행을 거부 |

개발 중 운영 광고를 요청하거나 클릭하지 않는다. 네이티브 플랫폼 App ID는 실제 앱 ID를 사용하지만, 광고 요청에 쓰는 ad unit ID는 위 모드에 따라 분리된다. App ID를 운영값으로 연결하는 것만으로 테스트 광고가 실제 광고로 바뀌지는 않는다.

## 빠른 테스트

```sh
flutter pub get
./scripts/run_admob_test.sh -d <device-id>
# Firebase나 실제 웹사이트 없이 내장 HTML + Google 테스트 광고 표시

flutter run --debug -t lib/main.dart --dart-define=ADMOB_TEST_MODE=true -d <device-id>
# 실제 서비스 WebView + Google 테스트 배너 통합 확인

flutter test test/admob_config_test.dart test/admob_banner_test.dart test/ad_consent_controller_test.dart
```

독립 테스트 화면에는 광고 상태와 재시도 버튼이 표시된다. 운영 배너에는 진단 메시지나 재시도 버튼이 없다. 광고가 없거나 동의 상태를 확인하지 못해도 앱을 사용할 수 있다. 분석 탭을 떠나거나 앱을 백그라운드로 보내면 배너를 해제한다. 운영 배너 로드 실패 시 30초, 60초, 120초 간격으로 최대 3회 재시도하며, 동의 변경·백그라운드 이동·화면 해제 시 예약을 취소한다.

## 실제 UMP 동의창 테스트

AdMob에 해당 앱의 유럽 규정 메시지를 게시한 뒤 다음 독립 진입점으로 확인한다. 실제 동의 컨트롤러와 SDK를 사용하지만, 광고 단위는 Google 샘플만 사용한다. 웹 화면과 Firebase는 초기화하지 않는다.

```sh
flutter run --debug -t lib/main_admob_consent_test.dart --dart-define=ADMOB_TEST_MODE=true -d <device-id>

# 실제 기기: UMP 로그에서 제공하는 해시를 추가한다. 소스에 기기 ID를 저장하지 않는다.
flutter run --debug -t lib/main_admob_consent_test.dart --dart-define=ADMOB_TEST_MODE=true --dart-define=UMP_TEST_DEVICE_ID=<device-hash> -d <device-id>
```

이 진입점은 EEA 디버그 설정을 전달하도록 구성되어 있다. 해당 설정만으로 실제 동의창이 표시됐다고 판단하지 않고 아래 SDK 진단값과 실행 화면을 함께 확인한다. 공식 UMP 문서에 따라 iOS Simulator 및 Android 에뮬레이터는 테스트 기기로 자동 인식된다. 실제 기기는 `UMP_TEST_DEVICE_ID`가 필요하며, 첫 실행 로그에서 SDK가 안내하는 해시를 사용한다. 네이티브 App ID는 운영 앱 ID이므로 게시된 해당 앱의 메시지를 조회한다.

`테스트 동의 초기화`는 이 화면에서만 UMP 상태를 초기화하고 다시 조회한다. `광고 개인정보 설정`은 SDK가 옵션을 요구할 때만 나타난다. 배너는 테스트 모드여도 실제 `canRequestAds` 결과를 통과해야 요청한다. 업데이트/폼 오류와 옵션 상태는 화면 및 `[UMP TEST]` 로그에서 확인한다. 폼 콜백 성공만으로 동의창이 표시되었다고 판단하지 않고, 실제 화면·선택·옵션 재열기까지 확인한다.

검증 상태: 진입점 정적 분석 및 Android 디버그 APK 빌드 통과. Android/iOS 두 앱의 UMP 메시지를 영어(`en`)·일본어(`ja`)·독일어(`de`)·러시아어(`ru`)·스페인어(`es`)·영국 영어(`en-GB`)·튀르키예어(`tr`)·포르투갈어(`pt-PT`)·프랑스어(`fr`) 9개 언어로 게시했다. ‘동의하지 않음’ 버튼 옵션을 포함하며 적용 지역은 EEA·영국·스위스인 기존 설정을 유지했다. 일반 앱의 동의 처리와 설정에는 테스트 지역이나 초기화 기능을 추가하지 않았다.

게시 전 SDK 확인: iPhone 16 / iOS 18.2 UMP 테스트 화면에서 정보 갱신 오류 4(`no forms configured` — 해당 iOS App ID의 양식 없음)를 확인했다. SDK `canRequestAds`는 `true`였지만 개인정보 옵션 상태가 `unknown`이어서 실제 컨트롤러의 광고 요청 허용은 `false`였고 배너가 나타나지 않았다. 테스트 전용 동의 초기화 후에도 같은 결과였다. 미구성 상태에서 광고를 막는 동작은 확인했으며, 실제 동의창 표시·거부 선택·개인정보 옵션 재열기는 검증하지 못했다.

게시 후 SDK 확인: Android와 iOS 모두 SDK 정보 갱신에 성공했다. 두 플랫폼의 진단값은 `consentStatus=ConsentStatus.notRequired`, `consentFormAvailable=false`, `canRequestAds=true`, `privacyOptionsRequired=notRequired`였다. Google 샘플 배너는 Android 320×50, iPhone 16 / iOS 18.2에서 393×61 크기로 로드·노출됐다. EEA 디버그 설정을 전달했지만 SDK는 동의가 필요 없다고 응답했고 동의창은 나타나지 않았다. 정확한 원인은 확정하지 않았으며, 실제 동의·거부·개인정보 옵션 재열기 검증은 미완료다.

당시 iOS 실행 로그 경로: `/private/tmp/trackfollows-release-1.2.5/ios-ump-test-post-publication.log`. 2026-10-01 확인에서는 해당 임시 디렉터리가 남아 있지 않았다.

게시 후 추가한 진단은 테스트 전용 `lib/main_admob_consent_test.dart`의 동의 상태·양식 사용 가능 여부 조회와 로그뿐이다. 이번 진단 추가로 운영 광고 코드나 업로드한 Android AAB를 변경하지 않았다.

## 웹 광고와의 연동

웹 프로젝트 `/Users/kimhyunjoong/Desktop/trackerfollows`의 UA 게이트와 15개 언어 개인정보처리방침은 2026-09-27 `https://trackfollows.com`에 배포했다. 현재 운영 배포는 `dpl_BBXeCZRhcyuTvRWRc4v3mWKvE2Ht`이며, UMP의 정책 URL은 `https://trackfollows.com/en/privacy`다. 이 페이지에서 다른 언어로 이동할 수 있다.

AdMob을 활성화한 앱은 최초 페이지 로드 전에 User-Agent에 `TrackFollows-NativeAds/1`을 붙인다. 이 앱에서는 웹 AdFit 슬롯을 만들지 않는다. 네이티브 광고의 동의 거부/미충전/오류 때에도 웹 광고로 되돌리지 않는다. 일반 브라우저 및 이전 앱은 기존 AdFit을 유지한다. UA 게이트가 숨기는 것은 광고 슬롯이며, 웹페이지의 카카오 광고 스크립트 자체는 불러올 수 있다. UMP 선택은 네이티브 AdMob에 적용되고 Google Analytics·Google Tag Manager·PostHog 및 웹 광고 스크립트를 제어하지 않는다.

로컬 웹을 사용할 때는 `--dart-define=TRACKFOLLOWS_URL=http://10.0.2.2:3000` (Android 에뮬레이터) 또는 `http://localhost:3000` (iOS Simulator)을 추가한다.

## 운영 구성

| 플랫폼 | App ID | 운영 배너 ad unit ID |
| --- | --- | --- |
| Android | `ca-app-pub-2951563150255051~7843766111` | `ca-app-pub-2951563150255051/5185165995` |
| iOS | `ca-app-pub-2951563150255051~4063741732` | `ca-app-pub-2951563150255051/4486413560` |

샘플 배너: Android `ca-app-pub-3940256099942544/9214589741`, iOS `ca-app-pub-3940256099942544/2435281174`.

운영에서는 온보딩을 마치고 앱 화면이 열린 뒤 세션당 한 번 UMP 정보를 갱신하고 필요한 동의창을 표시한다. `canRequestAds()` 및 개인정보 옵션 상태를 확인한 뒤에만 광고 SDK를 초기화한다. 설정에 개인정보 옵션이 필요한 경우 `광고 개인정보 설정` 메뉴가 나타난다. 옵션창을 여는 동안 광고를 해제하고 종료 후 상태를 다시 읽는다. 동의 정보는 UMP SDK가 관리하며, 앱이 별도 동의 값을 저장하거나 강제로 초기화하지 않는다.

현재 iOS ATT/IDFA 권한 요청은 추가하지 않았다. Google의 SKAdNetwork ID를 Info.plist에 등록했다. 미디에이션은 구성하지 않았다.

## 빌드

```sh
# 실제 배포용: 기본 진입점 lib/main.dart, 운영 단위는 UMP 승인 후 요청
flutter build appbundle --release --build-name=1.2.5 --build-number=37
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 flutter build ios --release --no-codesign

# 테스트 APK / iOS Simulator
flutter build apk --debug -t lib/main_admob_test.dart --dart-define=ADMOB_TEST_MODE=true
LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 flutter build ios --simulator --debug -t lib/main_admob_test.dart --dart-define=ADMOB_TEST_MODE=true
```

SDK: Flutter 3.35.5 / Dart 3.9.2 / google_mobile_ads 6.0.0. 기존 WebView와 호환되는 버전을 고정했다. Android 출시 후보는 `1.2.5+37`이며 Play 업로드 및 처리는 완료됐다. 현재 확인 가능한 원본은 [app-release.aab](/Users/kimhyunjoong/Documents/flutter/trackfollows/build/app/outputs/bundle/release/app-release.aab)다. 이전 `/private/tmp/trackfollows-release-1.2.5` 복사본은 없어졌지만 원본의 서명·버전·소스 일치를 재확인했으므로 이 사유로 재빌드하지 않는다. 내부 테스트 출시는 확인되지 않았다.

iOS는 이후 macOS 15.8.1 / Xcode 26.3 환경에서 1.2.5 (37) 서명·업로드·심사 제출을 완료했다. 아래 2026-09-27 기록의 환경·업로드 대기 상태는 과거 기록이며, 최신 상태는 [iOS 인계 문서](/Users/kimhyunjoong/Documents/flutter/trackfollows/docs/IOS_RELEASE_HANDOFF_20260929.md)를 따른다.

## 계정 및 배포 확인 기록 (2026-09-27)

아래는 당시 기록이다. 이후 Play 데이터 보안 게시와 광고 신고 변경은 문서 상단 및 2026-10-01 확인에, iOS 완료 상태는 인계 문서에 기록했다.

- 언어 추가 승인과 Chrome 파일 URL 접근 권한 문제는 해결했다.
- AdMob 계정 재활성화와 Android/iOS 앱 등록, 배너 단위 생성은 완료했다. 마지막 콘솔 확인에서 홈은 계정 미승인·인증 진행 중(2/4), 지급 프로필 완료로 표시했다. 두 앱 모두 검토 필요·광고 게재 제한(`Verify app to lift limit`) 상태였다. 이 승인 상태가 UMP 동의창 미제공의 원인인지는 확정하지 않았다.
- Android/iOS 두 앱의 UMP 메시지를 영어(`en`)·일본어(`ja`)·독일어(`de`)·러시아어(`ru`)·스페인어(`es`)·영국 영어(`en-GB`)·튀르키예어(`tr`)·포르투갈어(`pt-PT`)·프랑스어(`fr`) 9개 언어로 게시했다. ‘동의하지 않음’ 버튼 옵션을 포함하며 적용 지역은 EEA·영국·스위스인 기존 설정을 유지했다. 실제 EEA 동의창 검증은 별도로 완료해야 한다.
- 공개 개인정보처리방침은 15개 언어로 운영 반영했고, UMP의 두 앱에 `https://trackfollows.com/en/privacy`를 설정했다. 메시지 미설정 등으로 UMP가 요청을 허용하지 않으면 운영 배너는 숨겨진다.
- 웹 `app-ads.txt`에는 `google.com, pub-2951563150255051, DIRECT, f08c47fec0942fa0`이 있다. 초기 429 문제 이후 `/app-ads.txt`와 `/robots.txt`에 한정한 WAF 규칙 조정(v8)을 적용했고, 공개 HTTP 200과 정확한 행을 확인했다. 마지막 콘솔 확인에서도 Android의 기존 app-ads.txt 정보 불일치 안내가 남아 있었다. 이 확인에서는 인증 재시도를 추가로 실행하지 않았으며, Google 캐시가 원인인지는 확인되지 않았다.
- Play 데이터 보안의 공개 응답은 수집 여부 `아니요`인 상태다. 초안에는 `예`와 계정 생성 없음만 저장했다. 암호화 등 다른 문항은 아직 답변하지 않았으며 데이터 보안 변경을 제출하지 않았다.
- App Store Connect에는 `1.2.5` 버전 초안과 한국어·영어 설명/업데이트 내용, Marketing URL `https://trackfollows.com`을 저장했다. 나머지 22개 언어는 갱신하지 않았다. Marketing URL은 버전 출시 전까지 공개되지 않는다.
- App Store 개인정보에는 기존 7개 데이터 유형이 있으며 기기 ID와 대략적인 위치가 누락되어 있다. 실제 네이티브·웹 처리에 맞춰 스토어 답변을 완성해야 한다. 공개 정책 작성만으로 스토어 응답이 바뀌지는 않는다.
- Android `1.2.5+37` AAB를 Play에 업로드했고 처리가 완료됐다. 내부 테스트 릴리스 3(`/tracks/4701393217431835926/releases/3/review`)에는 이름 `1.2.5(37)-AdMobintegration`과 기존 8개 언어의 출시 노트가 저장되어 있다. 기존 내부 테스트 트랙은 일시중지 상태이며 ‘저장 및 출시’는 누르지 않았다. 검토 화면의 경고 1개는 기존 내부 테스트 버전 19의 minSdk 21에서 버전 37의 minSdk 24로 변경하면서 지원 기기 2,048개가 줄어든다는 내용이다. 현재 프로덕션 버전 36도 minSdk 24이므로 이번 업데이트가 프로덕션의 최소 Android 버전을 새로 높이는 것은 아니다.
- App Store Connect 라이선스 동의와 macOS/Xcode 업그레이드가 남아 있다. iOS 새 버전 빌드 업로드·심사 제출·출시는 수행하지 않았다. Android도 AAB 업로드 후 내부 테스트 출시·프로덕션 심사 제출·출시는 하지 않았다.

## 이번 변경 검증 (2026-09-27)

- 원본 프로젝트의 광고 설정/배너/동의 컨트롤러 테스트 37개 통과.
- Android `1.2.5+37` release AAB 빌드 통과: `/private/tmp/trackfollows-release-1.2.5/trackfollows-1.2.5+37-production.aab`. 테스트 37개와 관련 정적 분석, 번들 검사, 운영 App ID 및 서명이 Play 등록 서명과 일치하는지 확인했다. Play AAB 업로드 및 처리 완료를 확인했다. 내부 테스트 출시는 하지 않았다.
- 초기 광고 연동 검증에서 iOS release 무서명 빌드 통과: `build/ios/iphoneos/Runner.app` (34.5 MB). 당시 최종 Info.plist의 운영 App ID를 확인했다. 이 결과는 현재 `1.2.5+37`의 서명된 업로드용 IPA를 검증했다는 뜻이 아니다. IPA 서명·스토어 업로드·제출은 수행하지 않았다.
- 신규 광고 모듈 및 main/settings/privacy, 관련 테스트 파일의 정적 분석 통과.
- 실제 서비스 WebView를 사용하는 Android debug APK, iOS Simulator debug 빌드 통과.
- iPhone 16 / iOS 18.2에서 실제 서비스 화면 + Google 샘플 배너의 로드/노출 이벤트 확인. 설정 탭으로 이동 시 배너 제거, 분석 탭 복귀 시 재로드 확인.
- 광고 요청을 허용하지 않는 동의 상태, 동의 취소 중 지연 콜백, SDK 오류, 재시도 제한, 백그라운드/크기 변경을 가짜 SDK 기반 테스트로 검증했다. 실제 iOS UMP SDK에서도 양식 미구성 오류와 `unknown` 옵션 상태일 때 배너가 차단되는 것을 확인했다. 메시지 게시 후 Android/iOS 모두 정보 갱신 성공, 동의 상태 `notRequired`, 양식 사용 불가와 샘플 배너 로드·노출을 확인했다. 실제 EEA 메시지 표시·동의·거부·선택 변경은 아직 검증하지 못했다.

## 참고

- https://developers.google.com/admob/flutter/privacy
- https://developers.google.com/admob/flutter/test-ads
- https://developers.google.com/admob/flutter/banner
- https://developers.google.com/admob/android/privacy/play-data-disclosure
- https://developers.google.com/admob/ios/privacy/strategies


## 2026-10-01 Android 출시 준비 및 원본 재검증

- Play 데이터 보안 8개 유형을 다시 확인한 뒤 승인된 변경사항 1개의 게시 및 확인을 완료했다. 게시 개요의 최근 게시일은 2026-09-30이며, 이 게시 직후 대기 변경사항이 없고 공개 앱 목록에도 신고가 반영된 것을 확인했다. 세부 값은 [데이터 신고 문서](/Users/kimhyunjoong/Documents/flutter/trackfollows/docs/STORE_DATA_DISCLOSURES.md)에 유지한다.
- 광고 포함은 기존 No에서 Yes로, 광고 ID 사용도 No에서 Yes로 저장했다. 광고 ID 목적은 Analytics, Advertising or marketing, Fraud prevention/security/compliance 세 항목만 선택했다. 광고 ID 누락 관련 출시 오류를 끄는 항목은 선택하지 않았다. 이 저장과 프로덕션 심사 전송·공개 출시는 별개다.
- 프로덕션 릴리스에서 업로드된 버전 37을 라이브러리에서 선택하고 8개 언어 출시 노트를 복사했다. 전체 178개 국가, 100% 배포 설정으로 저장을 진행했다. 검토 화면은 출시 준비됨, 오류 없음, 지원 중단 기기 0대로 표시됐다. 이 준비 단계 이후 8개 언어 설명 저장과 변경사항 10개 심사 요청을 완료했다. 최종 상태는 아래 심사 요청 접수 기록을 따른다.
- 원본 AAB: `build/app/outputs/bundle/release/app-release.aab`, 2026-09-27 15:40 생성, 46,039,153바이트. SHA-256: `4a1af00b5d6a3c9ce256e6402a3883dfb3b3fe9650a1eaccb277224c5340cd82`.
- AAB 내부 매니페스트에서 `com.hyjoong.trackfollows`, versionName `1.2.5`, versionCode `37`, minSdk `24`, targetSdk `36`, 운영 AdMob App ID `ca-app-pub-2951563150255051~7843766111`을 직접 확인했다. 컴파일된 앱에는 운영 배너 ID `ca-app-pub-2951563150255051/5185165995`와 `TrackFollows-NativeAds/1`이 있고 Android 샘플 배너 ID는 없었다.
- `jarsigner -verify`는 통과했다. 업로드 인증서 SHA-256은 `54:05:90:E6:43:FA:51:15:49:59:25:D4:41:0F:2F:7B:1A:4E:67:ED:5B:D6:E0:3D:08:1F:1A:2F:1F:0E:8C:32`다. 자체 서명 인증서의 신뢰 체인 및 타임스탬프 경고는 있었지만 서명 무결성 검증은 성공했다. Play 등록 서명과의 일치는 2026-09-27 확인 기록이며 이번 파일 감사에서 Play 화면과 다시 비교하지는 않았다.
- 당시 production `app.dill`에 현재 운영 Dart 입력 16개 모두의 소스 바이트가 그대로 포함되어 있었다. 같은 빌드의 arm64-v8a/armeabi-v7a/x86_64 네이티브 결과와 AAB의 모든 로드 대상 ELF 섹션도 일치했다. Android 설정 파일에도 AAB 생성 이후 수정 흔적이 없었다. 현재 광고·동의·WebView·개인정보 소스와 다른 바이너리라는 근거가 없어 기존 37 재사용이 가능하다.
- 기존 37개 단위 테스트 결과는 2026-09-27 통과 기록이다. 이번에는 같은 테스트를 반복하거나 새 AAB를 만들지 않고 산출물 무결성과 소스 일치를 확인했다.
- 아직 확인하지 않은 범위: Play에서 설치한 최종 release 37의 첫 실행·온보딩·파일 분석·설정 왕복/백그라운드 복귀, 실제 EEA 양식의 동의·거부·개인정보 옵션 재열기. 기존 샘플 배너 노출 및 UMP `notRequired` 응답을 이 검증의 완료로 해석하지 않는다.
- 기기 조회 시 연결된 기기/실행 중인 에뮬레이터는 없었다. 기존 `Pixel_8_API_35` 등 Google Play 포함 API 35 AVD 5개와 이미지가 남아 있지만 임시 `codex_*` AVD 5개는 실제 디렉터리가 없어 사용할 수 없다. 이번 감사에서는 에뮬레이터 실행, 앱 설치, 기기 설정 변경을 하지 않았다.


## 2026-10-01 Android 심사 요청 접수 및 자동 사전검사

- 스토어 설명 8개 언어(`ko-KR`, `de-DE`, `es-419`, `en-US`, `ja-JP`, `zh-CN`, `zh-HK`, `fr-FR`)를 저장하고 성공 알림을 확인했다. 모든 분석이 기기에서 처리된다거나 서버 저장이 전혀 없다는 포괄적 문구를 Instagram 팔로워/팔로잉 파일의 로컬 분석 및 선택한 원본 파일의 서버 미업로드로 한정했다. 한국어에는 원본 파일·목록 서버 미저장과 광고·이용 분석 등의 처리는 개인정보처리방침 참조라는 설명도 추가했다. 제목, 짧은 설명, 기존 광고 포함 고지, 이미지는 보존했다.
- 프로덕션 release ID는 `18`이며 확인한 Play Console 경로는 `tracks/4697451165973592163/releases/18/review`다. 버전 `1.2.5 (37)`, 178개 국가 전체, 100% 배포 설정을 유지했다.
- 검토를 위해 변경사항 10개 제출을 누르고 확인 창의 검토를 위해 변경사항 전송까지 완료했다. 창이 닫힌 뒤 게시 개요 제목이 검토 중인 변경사항으로 바뀌었다. 제출 묶음은 프로덕션 1건, 스토어 설명 8개 언어, 광고 선언 1건의 총 10개다. 광고 ID 저장값은 제출 내용의 별도 참고 항목으로 확인했으며 10개에 추가 계산하지 않는다.
- 요청 당시 Google의 빠른 자동 검사가 실행 중이었고 최대 14분이 안내됐다. 검사가 성공적으로 완료되는 즉시 변경사항이 검토로 전송된다는 문구를 확인했다. 이때의 심사 요청 접수/자동 사전검사 상태는 아래 승인 후 게시 완료 기록으로 갱신됐다.
- 요청 당시 관리형 게시 ON을 유지했고 공개 버전은 `1.2.4 (36)`이었다. 이후 승인된 10개 변경사항의 별도 게시까지 완료했다. Data Safety의 기존 게시와 앱 버전의 게시 시점은 구분하며, EEA 및 Play 설치 release 실행 검증의 한계는 그대로 남는다.


## 2026-10-01 Android 1.2.5 (37) 프로덕션 게시 완료

- 새로고침 후 2026-10-01 승인 알림과 게시 가능한 변경사항 10개(프로덕션 1.2.5 (37), 스토어 설명 8개 언어, 광고 선언)를 확인했다. 변경사항 10개 게시를 누르고 확인 창의 변경사항 출시까지 완료했다.
- 처리 후 확인 창이 닫혔고 게시 준비 목록이 비었으며 최근 게시일이 2026-10-01로 바뀌었다. 앱 업데이트가 게시되었습니다 알림을 확인했다.
- 프로덕션 활성 트랙의 최신 릴리스는 `1.2.5 (37)-AdMob integration`, 대상은 178개 국가다. 출시 탭에 Google Play에 제공됨, 버전 코드 1개, 게시일 10월 1일 오후 11:05가 명시됐다. release ID `18`, 경로 `tracks/4697451165973592163/releases/18/review`는 동일하다.
- 준비 과정에서 설정한 전체 출시 100% 구성으로 게시했다. 최종 확인 페이지에 배포 비율이 별도로 표시되지는 않았으므로 이번 화면에서 100% 값을 새로 검증했다고 주장하지 않는다. 관리형 게시 ON에서 승인 후 필요한 별도 게시가 완료됐으며 더 이상 승인 대기/게시 전 상태가 아니다.
- 확인 창은 사용자 스토어에 반영되기까지 보통 1시간 이내의 추가 시간이 걸릴 수 있다고 안내했다. 모든 사용자·기기의 갱신 여부를 확인한 것은 아니다. Play에서 최종 release 37을 설치해 실행하는 검증과 실제 EEA 양식의 동의·거부·개인정보 옵션 재열기는 여전히 미완료다. 이번 게시 확인에서는 추가 바이너리 빌드나 앱 설치를 하지 않았다.
