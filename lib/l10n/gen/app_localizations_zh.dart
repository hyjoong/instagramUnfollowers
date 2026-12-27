// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get commonCancel => '取消';

  @override
  String get commonDelete => '刪除';

  @override
  String get commonRetry => '再試一次';

  @override
  String get commonUnfollowers => '沒回追我';

  @override
  String get commonFans => '我沒回追';

  @override
  String get commonMutual => '互追';

  @override
  String get commonFollowers => '粉絲';

  @override
  String get commonTotalFollowers => '粉絲總數';

  @override
  String get commonTotalFollowing => '追蹤總數';

  @override
  String get commonNewFollowers => '新粉絲';

  @override
  String get commonNotificationPermissionOff => '通知已關閉，請在裝置設定中允許通知。';

  @override
  String get navAnalyze => '分析';

  @override
  String get navHistory => '紀錄';

  @override
  String get navSettings => '設定';

  @override
  String get mainFilePickFailed => '無法選取檔案';

  @override
  String get mainPreparingResults => '正在準備結果';

  @override
  String get mainReminderPrompt => '下次分析後就能看到誰退追了你。要在 2 週後提醒你嗎？';

  @override
  String get mainReminderAction => '提醒我';

  @override
  String get mainReminderEnabled => '2 週後會提醒你。可以在設定中關閉。';

  @override
  String get mainExitTitle => '結束 App';

  @override
  String get mainExitMessage => '要結束 App 嗎？';

  @override
  String get mainExitConfirm => '結束';

  @override
  String get loadingTitle => 'IG 退追、沒回追查詢';

  @override
  String get loadingMessage => '載入中...';

  @override
  String get errorTitle => '連線錯誤';

  @override
  String get onboardingWelcomeTitle => '歡迎使用 TrackFollows';

  @override
  String get onboardingWelcomeBody => '分析你的 Instagram 粉絲資料，查看誰沒回追、和誰互追，以及追蹤日期。';

  @override
  String get onboardingSafeTitle => '安全又保護隱私';

  @override
  String get onboardingSafeBody => 'Instagram 檔案只在你的裝置上分析，不會要求登入或密碼。';

  @override
  String get onboardingEasyTitle => '簡單好用';

  @override
  String get onboardingEasyBody => '上傳 Instagram 資料檔，馬上就能看到結果。';

  @override
  String get onboardingReadyTitle => '準備好了';

  @override
  String get onboardingReadyBody => '開始分析你的 Instagram 粉絲吧！';

  @override
  String get onboardingSkip => '跳過';

  @override
  String get onboardingNext => '下一步';

  @override
  String get onboardingStart => '開始使用';

  @override
  String get historyTitle => '分析紀錄';

  @override
  String get historyLowOverlap => '這兩筆紀錄的粉絲幾乎沒有重疊，請確認是不是同一個帳號。';

  @override
  String get historyDeleteTitle => '刪除分析';

  @override
  String get historyDeleteMessage => '要刪除這筆分析嗎？';

  @override
  String get historyDeleted => '已刪除分析';

  @override
  String get historyDeleteFailed => '無法刪除';

  @override
  String get historyShareSubject => 'Instagram 分析結果';

  @override
  String get historyShareFooter => '由 TrackFollows App 製作';

  @override
  String get historyCompare => '比較兩筆紀錄';

  @override
  String get historyCompareSelected => '比較選取的紀錄';

  @override
  String historyCompareHint(String count) {
    return '請選擇兩筆要比較的紀錄（$count/2）';
  }

  @override
  String get historyEmptyTitle => '還沒有分析紀錄';

  @override
  String get historyEmptyBody => '分析結果會顯示在這裡';

  @override
  String historyExportedOn(String date) {
    return '$date 匯出';
  }

  @override
  String historyCounts(String followers, String following, String unfollowers) {
    return '粉絲 $followers · 追蹤中 $following · 沒回追我 $unfollowers';
  }

  @override
  String historyAnalyzedOn(String date) {
    return '分析日期：$date';
  }

  @override
  String get historyViewStats => '查看統計';

  @override
  String get historyShare => '分享';

  @override
  String get historyFirstRecord => '第一筆紀錄 · 下次分析後就會顯示變化';

  @override
  String get historyNoChange => '和上一筆紀錄相比，粉絲沒有變化';

  @override
  String get historyVsPrevious => '和上一筆紀錄相比';

  @override
  String historyLostCount(String count) {
    return '退追 $count';
  }

  @override
  String historyGainedCount(String count) {
    return '新粉絲 $count';
  }

  @override
  String get statsTitle => '分析結果';

  @override
  String get statsNotFoundTitle => '找不到分析資料';

  @override
  String get statsNotFoundBody => '資料已刪除或不存在';

  @override
  String get statsBack => '返回';

  @override
  String get statsSummary => '分析摘要';

  @override
  String get statsNoData => '沒有分析資料';

  @override
  String get statsDistribution => '粉絲分布';

  @override
  String get statsDetailedStats => '詳細統計';

  @override
  String get statsDetails => '詳細資訊';

  @override
  String get statsAnalysisDate => '分析日期';

  @override
  String statsMutualRate(String rate) {
    return '互追率：$rate%';
  }

  @override
  String get compareTitle => '比較紀錄';

  @override
  String get compareRecentStats => '最近一筆紀錄的統計';

  @override
  String compareAnalysisDay(String date) {
    return '$date（分析日期）';
  }

  @override
  String get compareAnalysisDayNote => '標示「分析日期」的是檔名裡沒有匯出日期的舊紀錄，所以改顯示分析當天的日期。';

  @override
  String get compareLostTitle => '退追你的人';

  @override
  String get compareLostEmpty => '這段期間沒有人退追你。';

  @override
  String get compareNewEmpty => '這段期間沒有新粉絲。';

  @override
  String get compareRenamedTitle => '改過用戶名稱的帳號';

  @override
  String get compareDisappearedNote =>
      '從名單中消失的帳號，有些可能不是退追，而是停用、刪除或改名。點個人檔案確認後，可以把這些帳號隱藏起來。';

  @override
  String get compareNoChange => '沒有變化';

  @override
  String get compareExportDateNote => '日期是檔案從 Instagram 匯出的日子。';

  @override
  String get compareChange => '變化';

  @override
  String get compareLost => '退追';

  @override
  String get compareVanishedTitle => '消失的帳號（可能已停用或刪除）';

  @override
  String get compareVanishedNote =>
      '這些互追帳號同時從你的粉絲和追蹤名單中消失了。比起退追，更可能是帳號停用或刪除，所以不算在退追裡。';

  @override
  String compareUncertainNote(String count) {
    return '其中 $count 個是你沒有追蹤的帳號，無法分辨是退追，還是帳號停用或刪除。點個人檔案可以確認。';
  }

  @override
  String get appSettingsTitle => 'App 設定';

  @override
  String get appSettingsAnalysisSection => '分析設定';

  @override
  String get appSettingsDataSection => '資料管理';

  @override
  String get appSettingsAnalysisNotify => '分析通知';

  @override
  String get appSettingsAnalysisNotifyBody => '分析完成時通知我';

  @override
  String get appSettingsAutoRefresh => '自動更新紀錄';

  @override
  String get appSettingsAutoRefreshBody => '自動更新紀錄資料';

  @override
  String get appSettingsClearHistory => '刪除分析紀錄';

  @override
  String get appSettingsClearHistoryBody => '刪除所有保存的分析資料';

  @override
  String get appSettingsExportAll => '匯出所有資料';

  @override
  String get appSettingsExportAllBody => '以文字匯出所有分析資料';

  @override
  String get appSettingsClearTitle => '刪除紀錄';

  @override
  String get appSettingsClearMessage => '要刪除所有分析紀錄嗎？刪除後無法復原。';

  @override
  String get appSettingsCleared => '已刪除分析紀錄';

  @override
  String get appSettingsClearFailed => '無法刪除紀錄';

  @override
  String get appSettingsNothingToExport => '沒有可以匯出的分析資料';

  @override
  String get appSettingsExportTitle => 'TrackFollows 分析資料匯出';

  @override
  String appSettingsExportCreated(String date) {
    return '建立日期：$date';
  }

  @override
  String appSettingsExportItem(String index) {
    return '分析 $index';
  }

  @override
  String get appSettingsExportDate => '日期';

  @override
  String get appSettingsExportFailed => '無法匯出資料';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsNotificationsSection => '通知';

  @override
  String get settingsRecheckTitle => '重新分析提醒';

  @override
  String get settingsRecheckBody => '分析 2 週後，提醒你用新檔案再查一次';

  @override
  String get settingsSupportSection => '支援與條款';

  @override
  String get settingsFaq => '常見問題';

  @override
  String get settingsTerms => '服務條款';

  @override
  String get settingsPrivacy => '隱私權政策';

  @override
  String get settingsAdPrivacy => '廣告隱私設定';

  @override
  String get settingsAppInfoSection => 'App 資訊';

  @override
  String get settingsAboutTitle => '關於 TrackFollows';

  @override
  String get settingsAboutBody =>
      'TrackFollows 是在你的裝置上分析 Instagram 資料的工具。廣告服務如何處理資訊，請參閱隱私權政策。';

  @override
  String settingsVersion(String version, String build) {
    return '版本 $version ($build)';
  }

  @override
  String get settingsCopyright =>
      '© 2025-2026 TrackFollows. All rights reserved.';

  @override
  String get settingsLanguage => '語言';

  @override
  String get settingsLanguageSystem => '使用裝置語言';

  @override
  String get settingsOpenLinkFailed => '無法開啟連結。';

  @override
  String get adConsentNotReady => '請重新開啟這個畫面再試一次。';

  @override
  String get adConsentPreparing => '廣告隱私設定還在載入，請稍後再試。';

  @override
  String get adConsentNothingToChange => '目前沒有可以更改的廣告隱私設定。';

  @override
  String get adConsentOpenFailed => '無法開啟隱私設定，請稍後再試。';

  @override
  String get adConsentStatusFailed => '無法確認隱私設定狀態，請稍後再試。';

  @override
  String get reminderTitle => '來看看誰退追你了';

  @override
  String get reminderBody => '距離上次分析已經 2 週。用新檔案再分析一次，看看這段期間誰退追了你。';

  @override
  String get reminderChannelName => '重新分析提醒';

  @override
  String get reminderChannelDescription => '分析 2 週後，提醒你用新檔案再查一次';

  @override
  String get hiddenTitle => '已隱藏的帳號';

  @override
  String get hiddenIntro =>
      '已隱藏的帳號不會出現在沒回追我、我沒回追和互追名單裡。點用戶名稱可以開啟 Instagram 個人檔案。';

  @override
  String get hiddenEmpty => '沒有隱藏的帳號';

  @override
  String get hiddenEmptyBody => '從沒回追我、我沒回追、互追名單或紀錄比較中隱藏的帳號，會顯示在這裡。';

  @override
  String get hiddenHide => '隱藏';

  @override
  String get hiddenReasonTitle => '為什麼要隱藏？';

  @override
  String get hiddenReasonInactive => '可能已停用或刪除';

  @override
  String get hiddenReasonRenamed => '改過用戶名稱';

  @override
  String get hiddenReasonOther => '只從名單隱藏';

  @override
  String get hiddenReasonUnknown => '之前隱藏的';

  @override
  String hiddenToast(String username) {
    return '已隱藏 @$username，之後的分析也不會列出。';
  }

  @override
  String get hiddenUndo => '復原';

  @override
  String get hiddenUnhide => '恢復顯示';

  @override
  String hiddenUnhidden(String username) {
    return '已恢復顯示 @$username。';
  }

  @override
  String hiddenOn(String date) {
    return '$date 隱藏';
  }

  @override
  String hiddenEntry(String count) {
    return '已隱藏的帳號（$count）';
  }

  @override
  String hiddenExcluded(String count) {
    return '不含已隱藏的 $count 個';
  }

  @override
  String get hiddenBadge => '已隱藏';

  @override
  String get hiddenListTitle => '只從名單隱藏的帳號';

  @override
  String get hiddenListNote => '如果退追你，仍會顯示在紀錄比較裡。';

  @override
  String get hiddenGoneTitle => '紀錄比較也不列入的帳號';

  @override
  String get hiddenGoneNote => '這些帳號看起來已停用、刪除或改名，所以紀錄比較時也不算在退追裡。';

  @override
  String get faqTitle => '常見問題';

  @override
  String get faqIsSafeQuestion => '這個服務安全嗎？';

  @override
  String get faqIsSafeAnswer =>
      'TrackFollows 不會要求你的 Instagram 密碼，也不會登入你的帳號。選取的檔案只在你的裝置上分析。使用狀況診斷和廣告服務的資料處理方式另有規定，請參閱隱私權政策。';

  @override
  String get faqDownloadTimeQuestion => '下載資料要多久？';

  @override
  String get faqDownloadTimeAnswer =>
      '匯出檔由 Instagram 準備，所需時間不一定。請留意 Instagram 的通知或到匯出畫面查看，準備好後再下載 ZIP。';

  @override
  String get faqWhatIsUnfollowerQuestion => '「沒回追我」是指退追我的人嗎？';

  @override
  String get faqWhatIsUnfollowerAnswer =>
      '不一定。「沒回追我」是指在你提供的檔案中，出現在追蹤名單、但不在粉絲名單裡的帳號，也可能包含從來沒追蹤過你的人。只有一份匯出檔，看不出對方以前有沒有追蹤過你，也看不出是什麼時候退追的。想知道 IG 上誰退追了你，之後在同一個瀏覽器分析新的匯出檔，我們會和上次的結果比對。';

  @override
  String get faqThreadsQuestion => '也能查 Threads（脆）誰沒回追嗎？';

  @override
  String get faqThreadsAnswer =>
      '可以。如果從 Instagram 下載的 ZIP 裡有 Threads 的粉絲和追蹤名單，除了 Instagram 的結果，還會另外顯示 Threads 的結果。在結果畫面上方就能切換 Instagram 和 Threads。Threads 粉絲和 Instagram 粉絲是分開的名單。';

  @override
  String get faqIsFreeQuestion => '使用這個服務要付費嗎？';

  @override
  String get faqIsFreeAnswer => '不用，完全免費，所有功能都可以免費使用。';

  @override
  String get faqIncorrectListQuestion => '為什麼沒回追名單和我想的不一樣？';

  @override
  String get faqIncorrectListAnswer =>
      '結果以匯出檔裡的名單為準，可能和目前 Instagram 上看到的不同。匯出時間、選擇的日期範圍，以及帳號停用、刪除或改名，都可能影響名單和人數。\n\n匯出時請選「所有時間」，並確認包含所有粉絲和追蹤名單檔案。即使是剛匯出的檔案，也無法保證和帳號目前的狀態完全相同。';

  @override
  String get faqFileSelectErrorQuestion => '無法選取 ZIP 檔';

  @override
  String get faqFileSelectErrorAnswer =>
      '如果是在 LINE 之類的通訊 App 裡打開連結，可能無法正常選取檔案。請改用 Chrome 或 Safari 等瀏覽器直接開啟網站再選取檔案，通常就能解決。';

  @override
  String get faqDataSecurityQuestion => '資料安全與隱私';

  @override
  String get faqDataSecurityAnswer =>
      'Instagram 原始檔案、帳號名稱和粉絲名單都不會傳送到伺服器分析。為了和上次的結果比較，粉絲和追蹤名單的用戶名稱只會儲存在這台裝置（瀏覽器或 App）上，隨時可以在結果畫面點「刪除紀錄」刪除。使用狀況診斷和廣告服務的相關資訊，請參閱隱私權政策。';
}
