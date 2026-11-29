# App Store privacy publication record for 1.2.5 (37)

Prepared and published 2026-09-30. All eleven approved entries are now published; this file retains its original DRAFT filename for continuity.

## Console state

Verified 2026-09-30 01:04 KST: **all eleven types below are configured and published in App Store Connect.**

- User ID removal was published. Customer Support, Other User Content, Device ID, Coarse Location, and Other Data Types were completed. The six pre-existing Email/Product/Advertising/Crash/Performance/Other Diagnostic entries were corrected to the approved table.
- Each wizard's purpose checkboxes and Linked/Tracking radio selections were checked before Publish. The page was then reloaded: it still listed eleven types, User ID was absent, every final purpose was visible, and no incomplete-type warning or active modal remained.
- Device ID alone is Tracking Yes. Crash Data, Performance Data, and Other Data Types are Not Linked; the other eight are Linked. All eleven are Collected Yes.
- Automatic approval review initially stopped Customer Support/Other User Content publication. Work paused without a workaround. The user subsequently explicitly approved the exact public eleven-row table: **“표대로 공개하고 심사 진행”**. Publication resumed under that approval; the remaining operations succeeded.
- Publish updated public App Store privacy metadata; it was not a version-specific draft save. App binary submission/review is a separate root release workflow and is not claimed complete by this document.
- Chrome extension browser ID: `1`; privacy tab ID: `1876587332`; [privacy page](https://appstoreconnect.apple.com/apps/6747464895/distribution/privacy). Overview remains open with no modal; browser ownership returned to root.

## Verified configuration

- Archive: com.hyjoong.trackfollows, 1.2.5 (37), minimum iOS 13.0, production main.dart, GMA 12.2.0 / UMP 3.1.0 / Firebase Messaging and Installations 11.10.0.
- Default AdRequest; UMP gates requests. No ATT request or NSUserTrackingUsageDescription found.
- GA property 481360170: Google Ads, AdMob and AdSense links all empty; Signals and user-provided data collection disabled. Advertising personalization allowed in 307/307 regions. Account Google products/services sharing disabled; aggregate anonymous modeling, support and business recommendations enabled.
- GTM-NGLWR7HM published v3 (2025-03-08): four Google/GA tags, three triggers, no Custom HTML. Base tag G-DDDV0CZQX8 fires on Initialization - All Pages. No new container version published.
- AdMob iOS app analytics link and user insight surveys disabled; publisher first-party ID enabled. Only default AdMob mediation group. Network lists 407 approved buyers; this number alone does not establish tracking.
- European consent message published 2026-09-27, English plus eight languages, assigned to Android com.hyjoong.trackfollows and iOS 6747464895. Both policy URLs are https://trackfollows.com/en/privacy.

## Final published 1.2.5 entries

All eleven published types are Collected = Yes. Abbreviations: TA = Third-Party Advertising; DA = Developer’s Advertising or Marketing; A = Analytics; F = App Functionality.

| Type | Final purposes | Linked | Tracking | Actual console status |
| --- | --- | --- | --- | --- |
| Device ID | TA, DA, A, F | Yes | Yes | **Published and verified** |
| Coarse Location | TA, DA, A, F | Yes | No | **Published and verified** |
| Product Interaction | TA, DA, A, F | Yes | No | **Published and verified** |
| Advertising Data | TA, DA, A | Yes | No | **Published and verified** |
| Crash Data | A | No | No | **Published and verified** |
| Performance Data | TA, DA, A, F | No | No | **Published and verified** |
| Other Diagnostic Data | TA, DA, A, F | Yes | No | **Published and verified** |
| Other Data Types | A | No | No | **Published and verified** |
| Email Address | F | Yes | No | **Published and verified** |
| Customer Support | F, A | Yes | No | **Published and verified** |
| Other User Content | A | Yes | No | **Published and verified** |

User ID is excluded; that removal was published. No separate account/user-level identifier transmission was found. Device/session identifiers are not treated as proof that Instagram usernames or account IDs are uploaded.

DA follows the installed GMA manifest, not a claim that the developer operates a separate marketing campaign. UMP adds F to Coarse Location, Product Interaction, and Performance Data. FCM adds F to Device ID and Other Diagnostic Data. No hypothetical future product feature was used as collection evidence.

## Tracking interpretation

The archive supports iOS 13. Google documents that IDFA is normally available on iOS 13 unless the user limits it. Device ID Tracking Yes therefore includes the supported older-OS default advertising-identifier path. This is a configuration-based disclosure, not a claim that old-device network traffic was captured.

On iOS 14.5+, Google requires ATT authorization to access IDFA. A label covering older-OS tracking does not itself establish that modern iOS must show ATT when no modern tracking occurs. Do not add an ATT prompt or raise minimum iOS solely to make labels match. If another actual cross-company tracking path is enabled, assess it separately.

Publisher first-party ID cannot connect activity across third-party apps according to Google. GA personalization eligibility and anonymous aggregate modeling alone are not proof of tracking. The deployed WebView AdFit script could not be checked through the earlier public request because Vercel returned 429; this is an unverified path, not proof of tracking or a demonstrated release blocker.

## Final classification evidence

1. **Crash and Performance: Linked No.** The installed native SDK manifests declare these diagnostics unlinked. Web duration/error telemetry uses per-attempt UUIDs or a fixed 30-minute tab-session UUID and categorical browser/OS/version information; person profiles and GeoIP are disabled, direct transport omits cookies/referrer, and no account ID, persistent device ID, or GA client-ID join was found. This is a best-available declaration based on the observed paths, not proof that every conceivable server operation is impossible. Unknown server behavior alone is not evidence for Linked Yes.
2. **Other Diagnostic: Linked Yes.** Root inspected the live public feedback form again on 2026-09-30. It specifically requests error descriptions and, when errors occur, a mobile device model. Those answers can be submitted together with the optional reply email. This concrete form path changes the app-wide classification even though SDK diagnostics themselves are unlinked.
3. **User ID: excluded.** No identify/user_id/account-ID path was found in telemetry or published GTM mappings. The live form explicitly says the signed-in Google account/email is not included in responses. The manually entered reply email is classified separately as Email Address. There is no basis to retain User ID solely because the old label included it.
4. **Feedback classifications.** The live form asks analysis success/partial/error, discovery channel, error description, accuracy, improvements/new features, satisfaction, erroneous device model, and optional reply email. Support/error requests are Customer Support (F/A); general survey/free-text feedback is Other User Content (A). The same submission can include the direct email identifier, so both content types are Linked Yes; no advertising reuse was found. Email Address is F/Linked Yes/Tracking No for replies. Optional input does not establish every condition for Apple's optional-disclosure exemption.
5. **Source limits.** Root read the live form without submitting it. The most recent public deployed HTML retrieval was blocked by Vercel 429 and was not bypassed. Existing deployment audit, current local source, and live remote account settings are distinguished; script load alone is not actual tracking evidence.

Live form: https://docs.google.com/forms/d/e/1FAIpQLSdvGGRUpRfsdiaE8p5YuJVKKaPX839We43AZeAUQXVLGhKXfg/viewform

Specific web evidence: `lib/analysis-telemetry.ts:84` (categorical environment), `:112` (new attempt UUID), `:117` (journey ID), `:135` (duration/error fields), `:147` (profile/GeoIP flags); `lib/journey-session.ts:2` and `:9` (30-minute tab UUID); `lib/telemetry-transport.ts:72` (cookie/referrer omission). These are in `/Users/kimhyunjoong/Desktop/trackerfollows`.

## Approval and verification record

The user approved the exact eleven-row public App Store disclosure table, exclusion of User ID, and older-iOS IDFA explanation with “표대로 공개하고 심사 진행”. This explicit approval resolved the earlier automatic-review rejection. No alternate execution path or publication retry was used before it arrived.

All eleven entries were published and verified in their configuration wizards. A final reload confirmed the eleven-type list, final purpose summaries, Device ID-only tracking, expected linkage badges, and absence of unfinished-data warnings. No credential, permission, GA/AdMob setting, or app source was changed by this privacy task. App review submission remains the separate release workflow.

## Sources

- https://developers.google.com/admob/ios/privacy/data-disclosure
- https://support.google.com/admob/answer/10115027?hl=en
- https://support.google.com/admob/answer/14199649?hl=en
- https://firebase.google.com/docs/ios/app-store-data-collection
- https://developer.apple.com/app-store/app-privacy-details/
- https://developer.apple.com/app-store/user-privacy-and-data-use/
- https://support.google.com/analytics/answer/1011397?hl=en

Local evidence is also recorded in STORE_DATA_DISCLOSURES.md and IOS_RELEASE_HANDOFF_20260929.md. This privacy task changed only the metadata recorded above and these documents. Certificate, signing, upload, and review work belong to the separate release workflow.
