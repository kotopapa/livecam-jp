// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Japan Live Camera Map';

  @override
  String get commonClose => 'Close';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonOk => 'OK';

  @override
  String get commonNext => 'Next';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonShare => 'Share';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonOpenInSafari => 'Open in Safari';

  @override
  String get commonSource => 'Source';

  @override
  String commonCameraCount(int count) {
    return '$count';
  }

  @override
  String get legalJapaneseAuthoritative =>
      'The Japanese text is the authoritative version. Translations are provided for reference only.';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSettingTitle => 'Language / 言語';

  @override
  String get languageNameJa => '日本語 (Japanese)';

  @override
  String get languageNameJaHira => 'やさしい日本語 (Easy Japanese)';

  @override
  String get languageNameEn => 'English';

  @override
  String get languageFollowSystem => 'Follow device setting';

  @override
  String get languageChooseTitle => 'Choose a language';

  @override
  String get tabMap => 'Map';

  @override
  String get tabList => 'List';

  @override
  String get tabBosai => 'Disasters';

  @override
  String get tabFavorites => 'Favorites';

  @override
  String get tabStockpile => 'Prepare';

  @override
  String get tabSettings => 'Settings';

  @override
  String get onboardingTitle1 => 'Find cameras on the map';

  @override
  String onboardingBody1(String count) {
    return 'Over $count live cameras across Japan are shown on the map, colour-coded by type (rivers, roads, coasts and more).';
  }

  @override
  String get onboardingTitle2 => 'Cameras that are down are hidden';

  @override
  String get onboardingBody2 =>
      'We check every camera regularly. Cameras we cannot reach are removed from the map, and the capture time is always shown.';

  @override
  String get onboardingTitle3 => 'Every source is credited';

  @override
  String get onboardingBody3 =>
      'Every video is shown together with its provider. All rights to the footage belong to the respective providers.';

  @override
  String get onboardingNotifyOptIn => 'Receive disaster alerts';

  @override
  String get onboardingNotifyOptInDetail =>
      'Notifies you of earthquakes of intensity 5-lower or above and Emergency Warnings (nationwide). You can change this later in Settings.';

  @override
  String get onboardingDisclaimerTitle => 'Please read before you start';

  @override
  String get onboardingAgreeAndStart => 'Agree and start';

  @override
  String get disclaimerText =>
      'Camera images show only a limited area. Images may be unclear depending on lighting and weather. When deciding whether to evacuate, follow river water-level information, weather warnings and the evacuation information issued by your local authority. This app provides reference information only.';

  @override
  String get updateRequiredTitle => 'Update required';

  @override
  String updateRequiredBody(String store) {
    return 'This version is no longer supported.\nPlease update to the latest version from $store.';
  }

  @override
  String updateOpenStore(String store) {
    return 'Open $store';
  }

  @override
  String get categoryRiver => 'Rivers';

  @override
  String get categoryRoad => 'Roads';

  @override
  String get categoryVolcano => 'Volcanoes';

  @override
  String get categoryDam => 'Dams';

  @override
  String get categoryCoast => 'Coasts';

  @override
  String get categoryPort => 'Ports';

  @override
  String get categoryScenic => 'Scenery';

  @override
  String get categoryHealing => 'Relaxing';

  @override
  String get categorySky => 'Sky';

  @override
  String get categoryOther => 'Other';

  @override
  String get pref01 => 'Hokkaido';

  @override
  String get pref02 => 'Aomori';

  @override
  String get pref03 => 'Iwate';

  @override
  String get pref04 => 'Miyagi';

  @override
  String get pref05 => 'Akita';

  @override
  String get pref06 => 'Yamagata';

  @override
  String get pref07 => 'Fukushima';

  @override
  String get pref08 => 'Ibaraki';

  @override
  String get pref09 => 'Tochigi';

  @override
  String get pref10 => 'Gunma';

  @override
  String get pref11 => 'Saitama';

  @override
  String get pref12 => 'Chiba';

  @override
  String get pref13 => 'Tokyo';

  @override
  String get pref14 => 'Kanagawa';

  @override
  String get pref15 => 'Niigata';

  @override
  String get pref16 => 'Toyama';

  @override
  String get pref17 => 'Ishikawa';

  @override
  String get pref18 => 'Fukui';

  @override
  String get pref19 => 'Yamanashi';

  @override
  String get pref20 => 'Nagano';

  @override
  String get pref21 => 'Gifu';

  @override
  String get pref22 => 'Shizuoka';

  @override
  String get pref23 => 'Aichi';

  @override
  String get pref24 => 'Mie';

  @override
  String get pref25 => 'Shiga';

  @override
  String get pref26 => 'Kyoto';

  @override
  String get pref27 => 'Osaka';

  @override
  String get pref28 => 'Hyogo';

  @override
  String get pref29 => 'Nara';

  @override
  String get pref30 => 'Wakayama';

  @override
  String get pref31 => 'Tottori';

  @override
  String get pref32 => 'Shimane';

  @override
  String get pref33 => 'Okayama';

  @override
  String get pref34 => 'Hiroshima';

  @override
  String get pref35 => 'Yamaguchi';

  @override
  String get pref36 => 'Tokushima';

  @override
  String get pref37 => 'Kagawa';

  @override
  String get pref38 => 'Ehime';

  @override
  String get pref39 => 'Kochi';

  @override
  String get pref40 => 'Fukuoka';

  @override
  String get pref41 => 'Saga';

  @override
  String get pref42 => 'Nagasaki';

  @override
  String get pref43 => 'Kumamoto';

  @override
  String get pref44 => 'Oita';

  @override
  String get pref45 => 'Miyazaki';

  @override
  String get pref46 => 'Kagoshima';

  @override
  String get pref47 => 'Okinawa';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSupportTitle => 'Support the developer';

  @override
  String get settingsSupportBody =>
      'From the price of a canned coffee (¥200). Help keep this independent app going';

  @override
  String get settingsSupportButton => 'Support';

  @override
  String get settingsSectionNotify => 'Disaster notifications';

  @override
  String get settingsQuakeTitle => 'Earthquakes of intensity 5-lower or above';

  @override
  String get settingsQuakeSubtitleOff =>
      'Get notified when a large earthquake occurs and jump to nearby cameras';

  @override
  String settingsQuakeSubtitleOn(String level) {
    return 'Notification level: $level';
  }

  @override
  String get settingsWarningTitle => 'Emergency Warnings';

  @override
  String get settingsWarningSubtitle =>
      'Get notified when an Emergency Warning is issued for heavy rain, storms, storm surges and more';

  @override
  String get settingsSnowWarningSubtitle =>
      'Get notified when these warnings are issued for the areas you select';

  @override
  String get settingsSnowAreaWholePref => 'Entire prefecture';

  @override
  String get settingsSnowAreaHint =>
      'Choose an entire prefecture or individual municipalities. If you select none, all of Japan is covered. Municipal areas follow the JMA\'s divisions.';

  @override
  String get settingsNotifyArea => 'Areas to be notified about';

  @override
  String get settingsNotifyAreaAll => 'All of Japan';

  @override
  String settingsNotifyAreaSummary(String first, int count) {
    return '$first and $count areas';
  }

  @override
  String get settingsNotifyAreaHint =>
      'You will only be notified about warnings for the prefectures you select. If you select none, all of Japan is covered.';

  @override
  String get settingsNotifyAreaResetAll => 'Reset to all of Japan';

  @override
  String get settingsNotifyLevel => 'Notification level';

  @override
  String get settingsNotifyLevelSpecialOnly =>
      'Emergency Warnings only (Level 5)';

  @override
  String get settingsNotifyLevelDangerUp =>
      'From Urgent Warnings (Level 4 and above)';

  @override
  String get settingsNotifyLevelNote =>
      'Urgent Warnings correspond to Alert Level 4 for heavy rain, floods, storm surges and landslides';

  @override
  String get settingsNotifyDelayNote =>
      'Notifications may arrive 5–15 minutes after the JMA announcement. They are not a substitute for Earthquake Early Warnings.';

  @override
  String get settingsNotifyDenied =>
      'Notifications are not allowed. Please enable them in your device\'s Settings app.';

  @override
  String get settingsSectionData => 'Data';

  @override
  String get settingsWifiOnly => 'Load images on Wi-Fi only';

  @override
  String get settingsWifiOnlySubtitle =>
      'Saves mobile data (the map and camera list still work)';

  @override
  String get settingsClearCache => 'Clear cache';

  @override
  String get settingsClearCacheSubtitle =>
      'Deletes saved data such as the camera list and downloads it again';

  @override
  String get settingsClearCacheDone => 'Cache cleared and data reloaded';

  @override
  String get settingsSectionFilterDefaults => 'Default filters';

  @override
  String get settingsShowWorld => 'Show cameras outside Japan';

  @override
  String get settingsVideoOnly => 'Video cameras only';

  @override
  String get settingsHideUncertain => 'Hide cameras with imprecise locations';

  @override
  String get settingsHideUncertainSubtitle =>
      'Hides pins with a yellow outline (approximate or representative points)';

  @override
  String get settingsFilterDefaultsNote =>
      'These settings become the starting state next time you open the app (you can also change them temporarily from the map legend)';

  @override
  String get settingsSectionRequest => 'Camera requests';

  @override
  String get settingsRequestForm => 'Request form';

  @override
  String get settingsRequestFormSubtitle =>
      'Use this form to request a new camera or ask for one to be removed (no sign-in needed). Removal requests from camera owners and operators are handled promptly.';

  @override
  String get settingsSectionLicense => 'Sources and licences';

  @override
  String get settingsAttributionList => 'List of sources and licences';

  @override
  String get settingsAttributionListSubtitle =>
      'Every provider of the camera footage';

  @override
  String get settingsTerms => 'Terms of Use';

  @override
  String get settingsPrivacy => 'Privacy Policy';

  @override
  String get settingsLegalJapaneseOnly =>
      'The Terms of Use and Privacy Policy are available in Japanese only (the Japanese text is authoritative)';

  @override
  String get settingsSectionAbout => 'About this app';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsInvite => 'Invite a friend';

  @override
  String settingsInviteSubtitle(String store) {
    return 'Share the $store page by QR code or link';
  }

  @override
  String settingsInviteDialogBody(String store) {
    return 'Scan the QR code or send the link to open the $store page';
  }

  @override
  String get settingsInviteShareText =>
      'Japan Live Camera Map - rivers, roads and disaster info';

  @override
  String get settingsLinkCopied => 'Link copied';

  @override
  String get settingsReview => 'Rate this app';

  @override
  String settingsReviewSubtitle(String store) {
    return 'Write a review on $store';
  }

  @override
  String get settingsOtherApps => 'More apps by the developer';

  @override
  String get settingsShowMoreApps => 'See more apps';

  @override
  String get settingsSectionDisclaimer => 'Disclaimer';

  @override
  String get settingsOssLicenses => 'Open-source licences';

  @override
  String get settingsNotifyDiag => 'Notification diagnostics';

  @override
  String get settingsNotifyDiagSubtitle =>
      'Check the state when notifications do not arrive';

  @override
  String get settingsNotifyDiagUnlocked =>
      'Notification diagnostics are now shown (inside Disaster notifications)';

  @override
  String settingsNotifyPermission(String value) {
    return 'Permission: $value';
  }

  @override
  String settingsNotifyApns(String value) {
    return 'APNs token: $value';
  }

  @override
  String get settingsNotifyFcm => 'FCM token:';

  @override
  String get settingsCopyToken => 'Copy token';

  @override
  String get settingsTokenCopied => 'FCM token copied';

  @override
  String get settingsCrashDiag => 'Crash diagnostics';

  @override
  String get settingsCrashDiagSubtitle =>
      'View and copy force-quit records (MetricKit)';

  @override
  String get settingsCrashDiagNone => 'No diagnostic data yet';

  @override
  String get settingsCrashDiagNoneHint =>
      'No diagnostic data yet.\nRecords appear after you restart the app following a crash';

  @override
  String get settingsCopyFullText => 'Copy all';

  @override
  String get settingsJsonCopied => 'Diagnostic JSON copied';

  @override
  String get attributionScreenTitle => 'Sources and licences';

  @override
  String get attributionOpenYoutube => 'View the provider on YouTube';

  @override
  String get attributionOpenSite => 'Open the provider\'s site';

  @override
  String listTitle(int count) {
    return 'List ($count)';
  }

  @override
  String get listSearchHint => 'Search by camera, river or road name';

  @override
  String get listEmpty => 'No cameras match your filters';

  @override
  String get listRanking => 'Ranking';

  @override
  String get viewHistoryTitle => 'Viewing history';

  @override
  String get viewHistoryEmpty =>
      'No viewing history yet.\nCameras you open will be listed here.';

  @override
  String get viewHistoryNote =>
      'Saved on this device only. Up to 500 cameras are kept, newest first.';

  @override
  String get viewHistoryClearConfirm => 'Clear all viewing history?';

  @override
  String favoritesTitle(int count) {
    return 'Favorites ($count)';
  }

  @override
  String get favoritesEmpty =>
      'You have no favorites yet.\nOpen a camera on the map and tap the star to add it.';

  @override
  String get favoritesEmptyFiltered => 'No favorites match your filters';

  @override
  String get favoritesSort => 'Sort';

  @override
  String get favoritesSortNewest => 'Newest first';

  @override
  String get favoritesSortOldest => 'Oldest first';

  @override
  String get favoritesSortName => 'By name';

  @override
  String get favoritesSortCategory => 'By category';

  @override
  String get favoritesToggleView => 'Change view';

  @override
  String get favoritesRefreshAll => 'Refresh all (3 at a time)';

  @override
  String get favoritesVideoOnly => 'Video only';

  @override
  String get favoritesSortCustom => 'My order';

  @override
  String get favoritesReorder => 'Reorder (drag)';

  @override
  String get favoritesReorderTitle => 'Reorder favorites';

  @override
  String get favoritesReorderDone => 'Done';

  @override
  String get favoritesReorderHint =>
      'Press and hold the handle on the right and move it up or down. The Home Screen widget uses this order too.';

  @override
  String get rankingTitle => 'National ranking';

  @override
  String get rankingModeNow => 'Trending now (24h top 10)';

  @override
  String get rankingModeWeek => 'Most viewed (7-day top 30)';

  @override
  String get rankingModeFavorites => 'Most favorited (Top 20)';

  @override
  String get rankingNote =>
      'Based on anonymous statistics from all users (updated daily)';

  @override
  String get rankingEmpty => 'No data yet (updated once a day)';

  @override
  String get rankingPreparing =>
      'The national ranking is being prepared.\nData is aggregated every three hours.';

  @override
  String get rankingFetchFailed => 'Could not load the data';

  @override
  String rankingFetchFailedHttp(int code) {
    return 'Could not load the data (HTTP $code)';
  }

  @override
  String get rankingUnitViews => 'views';

  @override
  String get rankingUnitFavorites => 'favorites';

  @override
  String get detailLive => 'Live';

  @override
  String get detailLiveOffline => 'Not streaming right now';

  @override
  String get detailLiveOfflineHint =>
      'This channel is not live at the moment (e.g. outside business hours). It will appear automatically once streaming starts.';

  @override
  String get detailTimeUnknown => 'Capture time unknown';

  @override
  String detailRefreshEvery(int sec) {
    return 'Updates every $sec s';
  }

  @override
  String detailRefreshIn(int sec) {
    return '$sec s';
  }

  @override
  String get detailRefreshNow => 'Refresh';

  @override
  String get detailPosRepresentative => 'Approximate area location';

  @override
  String get detailPosApprox => 'Approximate location';

  @override
  String get detailNotUpdating => 'Image is not updating';

  @override
  String get detailWorld => 'Outside Japan';

  @override
  String get detailCategoryAndPlace => 'Category and location';

  @override
  String get detailOpenMap => 'View on map';

  @override
  String get detailHotelsTitle => 'Find hotels nearby';

  @override
  String get detailOpenSourceSite => 'Open the source site';

  @override
  String get detailOpenYoutube => 'Watch on YouTube';

  @override
  String get detailOpenChannel => 'Open the channel page';

  @override
  String get detailOpenOriginalPage => 'Open the original page';

  @override
  String get detailWatchVideo => 'Watch video';

  @override
  String get detailReportProblem => 'Report a problem with this camera';

  @override
  String get detailNearby => 'Nearby cameras';

  @override
  String detailDistanceKm(String km) {
    return 'About $km km';
  }

  @override
  String get detailWifiOnlyBlocked =>
      'Your settings only allow images to load on Wi-Fi';

  @override
  String get detailNoImage => 'The image is not available right now';

  @override
  String get detailEmbedBlockedYoutube =>
      'The provider does not allow this video\nto be played inside the app';

  @override
  String get detailEmbedBlockedPage =>
      'The provider\'s terms do not allow this\nto be shown inside the app';

  @override
  String get detailIHighwayTitle =>
      'View the live camera on\nNEXCO\'s official iHighway site';

  @override
  String get detailIHighwayBody =>
      'Tap to open the official site in an in-app browser and\njump automatically to this camera\'s location';

  @override
  String get detailIHighwayHost => 'ihighway.jp (official NEXCO site)';

  @override
  String get detailMapTileGsi => 'GSI Tiles';

  @override
  String get elevationLoading => 'Elevation …';

  @override
  String elevationValue(String value, String source) {
    return 'Elevation $value ($source)';
  }

  @override
  String timeTakenAt(String time, String relative) {
    return 'Captured $time$relative';
  }

  @override
  String get timeRelJustNow => ' (just now)';

  @override
  String timeRelMinutes(int n) {
    return ' ($n min ago)';
  }

  @override
  String timeRelHours(int n) {
    return ' ($n h ago)';
  }

  @override
  String timeMonthDay(int month, int day) {
    return '$month/$day';
  }

  @override
  String get intensity5Lower => '5-lower';

  @override
  String get intensity5Upper => '5-upper';

  @override
  String get intensity6Lower => '6-lower';

  @override
  String get intensity6Upper => '6-upper';

  @override
  String get quakeLevel5Lower => 'Intensity 5-lower or above';

  @override
  String get quakeLevel5Upper => 'Intensity 5-upper or above';

  @override
  String get quakeLevel6Lower => 'Intensity 6-lower or above';

  @override
  String get warning02 => 'Snowstorm Warning';

  @override
  String get warning03 => 'Heavy Rain Warning';

  @override
  String get warning04 => 'Flood Warning';

  @override
  String get warning05 => 'Storm Warning';

  @override
  String get warning06 => 'Heavy Snow Warning';

  @override
  String get warning07 => 'High Wave Warning';

  @override
  String get warning08 => 'Storm Surge Warning';

  @override
  String get warning09 => 'Landslide Warning';

  @override
  String get warning43 => 'Heavy Rain Urgent Warning';

  @override
  String get warning44 => 'Flood Urgent Warning';

  @override
  String get warning48 => 'Storm Surge Urgent Warning';

  @override
  String get warning49 => 'Landslide Urgent Warning';

  @override
  String get warning32 => 'Snowstorm Emergency Warning';

  @override
  String get warning33 => 'Heavy Rain Emergency Warning';

  @override
  String get warning34 => 'Flood Emergency Warning';

  @override
  String get warning35 => 'Storm Emergency Warning';

  @override
  String get warning36 => 'Heavy Snow Emergency Warning';

  @override
  String get warning37 => 'High Wave Emergency Warning';

  @override
  String get warning38 => 'Storm Surge Emergency Warning';

  @override
  String get warning39 => 'Landslide Emergency Warning';

  @override
  String get advisory10 => 'Heavy Rain Advisory';

  @override
  String get advisory12 => 'Heavy Snow Advisory';

  @override
  String get advisory13 => 'Gale and Snow Advisory';

  @override
  String get advisory14 => 'Thunderstorm Advisory';

  @override
  String get advisory15 => 'Gale Advisory';

  @override
  String get advisory16 => 'High Wave Advisory';

  @override
  String get advisory17 => 'Snow Melting Advisory';

  @override
  String get advisory18 => 'Flood Advisory';

  @override
  String get advisory19 => 'Storm Surge Advisory';

  @override
  String get advisory20 => 'Dense Fog Advisory';

  @override
  String get advisory21 => 'Dry Air Advisory';

  @override
  String get advisory22 => 'Avalanche Advisory';

  @override
  String get advisory23 => 'Low Temperature Advisory';

  @override
  String get advisory24 => 'Frost Advisory';

  @override
  String get advisory25 => 'Ice Accretion Advisory';

  @override
  String get advisory26 => 'Snow Accretion Advisory';

  @override
  String get advisory29 => 'Landslide Advisory';

  @override
  String get mapLocationDenied =>
      'Location access is not allowed (you can change this in Settings)';

  @override
  String get mapLocationFailed => 'Could not get your current location';

  @override
  String get mapLegendTitle => 'Filter cameras';

  @override
  String get mapLegendSearchHint =>
      'Search by camera, provider, river or road name';

  @override
  String get mapFilterFavoritesOnly => 'Favorites only';

  @override
  String get mapFilterOkOnly => 'Working cameras only';

  @override
  String get mapFilterIntro =>
      'Changes apply right away. The map layer stays the same.';

  @override
  String get mapFilterBackToMap => 'Back to map';

  @override
  String get mapLegendLiveDot => 'Red dot = video (live stream)';

  @override
  String get mapLegendUncertain =>
      'Yellow outline = imprecise location (approximate)';

  @override
  String get mapLegendFrozen => 'Faded = image has not updated for a long time';

  @override
  String get mapLegendFavorite => 'Gold star = in your favorites';

  @override
  String get mapLegendCluster =>
      'Numbered circle = group of nearby cameras (tap to zoom in)';

  @override
  String get mapSearchTitle => 'Search places and cameras';

  @override
  String get mapSearchHint =>
      'Place, address or camera name (e.g. Shibuya, Sumida River)';

  @override
  String get mapSearchNotFound =>
      'Nothing found. Try a place name, address or camera name.';

  @override
  String get mapSearchSectionCameras => 'Cameras';

  @override
  String get mapSearchSectionPlaces => 'Places';

  @override
  String get placeSearchBack => 'Back';

  @override
  String get placeSearchClear => 'Clear';

  @override
  String get placeSearchFillTooltip => 'Put this suggestion in the search box';

  @override
  String get placeSearchClearAll => 'Clear all';

  @override
  String get placeSearchClearAllConfirm => 'Clear all recent searches?';

  @override
  String get placeSearchRemoveOne => 'Remove from history';

  @override
  String get placeSearchRecentTitle => 'Recent searches';

  @override
  String mapPointCameras(int count) {
    return 'Cameras here ($count)';
  }

  @override
  String mapFilteredCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString shown (filtered)';
  }

  @override
  String mapTotalCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString cameras';
  }

  @override
  String get mapCountLoading => 'Loading…';

  @override
  String get mapCountNoMatch => 'No cameras match these filters';

  @override
  String get mapClearFilters => 'Clear';

  @override
  String get mapLayersTooltip => 'Map layers';

  @override
  String get mapPanelSearchHint => 'Search by place or camera name';

  @override
  String get mapPanelRoute => 'Route';

  @override
  String get mapPanelLayers => 'Layers';

  @override
  String get mapPanelLayersOn => 'Layers ON';

  @override
  String get mapPanelFilter => 'Filter';

  @override
  String mapPanelFilterCount(int count) {
    return 'Filter ($count)';
  }

  @override
  String get mapPanelMore => 'More';

  @override
  String get mapPanelMoreTitle => 'Map controls';

  @override
  String get mapPanelMoreSubtitle => 'Your usual spots, and the road ahead';

  @override
  String get mapZoomIn => 'Zoom in';

  @override
  String get mapZoomOut => 'Zoom out';

  @override
  String get mapMyLocation => 'My location';

  @override
  String get mapSheetTitle => 'Layers & Filter';

  @override
  String mapSheetLayerPrefix(String name) {
    return 'Layer: $name';
  }

  @override
  String get bosaiTitle => 'Disaster updates';

  @override
  String get bosaiTabQuake => 'Quake & Tsunami';

  @override
  String get bosaiTabWarning => 'Weather warnings';

  @override
  String get bosaiTabHeat => 'Heat';

  @override
  String get bosaiWarnHereTitle => 'Warnings where you are';

  @override
  String get bosaiWarnHereNone => 'No warnings or advisories in effect';

  @override
  String get bosaiWarnHereUnavailable =>
      'Could not get warnings for your location';

  @override
  String get bosaiNoWarnings =>
      'No warnings or advisories are currently in effect';

  @override
  String get bosaiWarningNoteNone =>
      'Source: JMA. No Warnings or Emergency Warnings are in effect. Areas with advisories only are listed above.';

  @override
  String get bosaiWarningNote =>
      'Source: JMA Weather Warnings and Advisories. Tap a prefecture to see its cameras.';

  @override
  String bosaiAdvisoryRegions(int count) {
    return 'Areas under advisory ($count prefectures)';
  }

  @override
  String bosaiWarningAreasTitle(String pref) {
    return 'Areas under warning in $pref';
  }

  @override
  String bosaiAdvisoryAreasTitle(String pref) {
    return 'Areas under advisory in $pref';
  }

  @override
  String get bosaiMuniNote =>
      'Source: JMA. Tap a municipality to see its cameras.';

  @override
  String get bosaiMuniFetchFailed => 'Could not load the detailed area list';

  @override
  String get bosaiMuniNone => 'No municipalities are currently affected';

  @override
  String bosaiCameraCount(int count) {
    return '$count cameras';
  }

  @override
  String get bosaiNoCamera => 'No cameras';

  @override
  String bosaiMuniCamerasTitle(String name) {
    return 'Cameras in $name (warning in effect)';
  }

  @override
  String get settingsJmaDictionary => 'About the disaster-term translations';

  @override
  String get settingsJmaDictionaryNote =>
      'Translations of warning names, advisory names and seismic intensity follow the JMA Multilingual Dictionary of Weather Information Terms. Source: Japan Meteorological Agency website';

  @override
  String get hazardFloodTitle =>
      'Flood inundation area (maximum assumed scale)';

  @override
  String get hazardLandslideTitle => 'Landslide hazard area';

  @override
  String get hazardTsunamiTitle => 'Tsunami inundation assumption';

  @override
  String get hazardHightideTitle => 'Storm surge inundation area';

  @override
  String get hazardLandslideSteepSlope => 'Steep slope';

  @override
  String get hazardLandslideDebrisFlow => 'Debris flow';

  @override
  String get hazardLandslideSlide => 'Landslide';

  @override
  String get hazardDisclaimer =>
      'For up-to-date and detailed information, check your municipality’s hazard map. Follow the evacuation information issued by your local government.';

  @override
  String get facilityKindWater =>
      'Water supply points and emergency water facilities';

  @override
  String get facilityKindStock => 'Emergency supply warehouses';

  @override
  String get facilityKindFireWater =>
      'Firefighting water supply (hydrants and cisterns)';

  @override
  String get facilityKindWaterShort => 'Water supply';

  @override
  String get facilityKindStockShort => 'Supply warehouse';

  @override
  String get facilityKindFireWaterShort => 'Fire water';

  @override
  String get facilityDisclaimer =>
      'Only for municipalities that publish this data. Check with each municipality for the latest information.';

  @override
  String get facilityNoData => 'No data yet for this area';

  @override
  String get shelterHazardFlood => 'Flood';

  @override
  String get shelterHazardSediment => 'Landslide';

  @override
  String get shelterHazardHightide => 'Storm surge';

  @override
  String get shelterHazardEarthquake => 'Earthquake';

  @override
  String get shelterHazardTsunami => 'Tsunami';

  @override
  String get shelterHazardFire => 'Fire';

  @override
  String get shelterHazardInlandFlood => 'Inland flooding';

  @override
  String get shelterHazardVolcano => 'Volcano';

  @override
  String get shelterDisclaimer =>
      'Check with each municipality for the latest and more detailed information.';

  @override
  String get riskLandTitle => 'Landslide Risk Map (Kikikuru)';

  @override
  String get riskInundTitle => 'Inundation Risk Map (Kikikuru)';

  @override
  String get riskFloodTitle => 'Flood Risk Map (Kikikuru)';

  @override
  String get riskLandSubtitle =>
      'Risk of landslides (1 km mesh, updated every 10 minutes)';

  @override
  String get riskInundSubtitle =>
      'Risk of inundation (1 km mesh, updated every 10 minutes)';

  @override
  String get riskFloodSubtitle =>
      'Risk of flooding (by river, updated every 10 minutes)';

  @override
  String get riskLevelWatch => 'Stay alert';

  @override
  String get riskLevelCaution => 'Caution';

  @override
  String get riskLevelWarning => 'Warning';

  @override
  String get riskLevelDanger => 'Danger';

  @override
  String get riskLevelCritical => 'Imminent';

  @override
  String get wbgtLevelDanger => 'Danger';

  @override
  String get wbgtLevelSevereWarning => 'Severe warning';

  @override
  String get wbgtLevelWarning => 'Warning';

  @override
  String get wbgtLevelCaution => 'Caution';

  @override
  String get wbgtLevelSafe => 'Nearly safe';

  @override
  String get heatAlertSpecial => 'Heat Stroke Emergency Alert';

  @override
  String get heatAlertSpecialPending => 'Heat Stroke Emergency Alert (pending)';

  @override
  String get heatAlertWarning => 'Heat Stroke Alert';

  @override
  String get heatAlertDisclaimer =>
      'This is reference information. Check the official Heat Illness Prevention Information site for authoritative announcements.';

  @override
  String get languageNameZhHans => '简体中文 (Chinese, Simplified)';

  @override
  String get languageNameZhHant => '繁體中文 (Chinese, Traditional)';

  @override
  String get languageNameKo => '한국어 (Korean)';

  @override
  String get languageNameVi => 'Tiếng Việt (Vietnamese)';

  @override
  String get mapLayerPanelSubtitle =>
      'Only one layer at a time can be overlaid on the map.';

  @override
  String get mapControllerExpand => 'Expand';

  @override
  String get mapControllerCollapse => 'Collapse';

  @override
  String get mapLayerNone => 'None';

  @override
  String get mapLayerSectionWeather => 'Weather';

  @override
  String get mapLayerRainRadarTitle => 'Rain cloud radar (now)';

  @override
  String get mapLayerRainRadarSubtitle =>
      'High-resolution Precipitation Nowcasts, updated every 5 minutes';

  @override
  String get mapLayerQuakesTitle => 'Hypocenter';

  @override
  String get mapQuakePeriodLabel => 'Earthquakes in';

  @override
  String get mapQuakePeriodDay => '24 hours';

  @override
  String get mapQuakePeriodWeek => '7 days';

  @override
  String get mapQuakePeriodMonth => '30 days';

  @override
  String get mapLayerRain24hTitle => '24-hour precipitation';

  @override
  String get mapLayerRain24hSubtitle =>
      'JMA Radar/Raingauge-Analyzed Precipitation, plus AMeDAS observations when zoomed in';

  @override
  String get mapLayerSectionHazard => 'Hazard maps';

  @override
  String get mapLayerSectionOther => 'Other';

  @override
  String get mapHazardLandslideSubtitle =>
      'Steep slopes, debris flows and landslides (yellow = hazard area / red = special hazard area)';

  @override
  String get mapHazardDepthSubtitle =>
      'Expected inundation depth shown by color';

  @override
  String get mapShelterTitle => 'Evacuation site';

  @override
  String get mapLayerShelterTitle =>
      'Evacuation sites (designated emergency evacuation sites and designated shelters)';

  @override
  String get mapLayerShelterSubtitle =>
      'Shown when you zoom in. Can be filtered by disaster type.';

  @override
  String get mapFacilityTitle => 'Disaster response facilities';

  @override
  String get mapLayerFacilityTitle =>
      'Disaster response facilities (water supply points and emergency stockpile warehouses)';

  @override
  String get mapLayerFacilitySubtitle =>
      'Shown when you zoom in. Can be filtered by type.';

  @override
  String mapQuakeNearbyTitle(int count) {
    return 'Earthquakes near here ($count)';
  }

  @override
  String get mapQuakeUnknownPlace => 'Hypocenter (details not yet announced)';

  @override
  String mapQuakeMaxIntensity(String value) {
    return 'Maximum seismic intensity $value';
  }

  @override
  String mapNearbyCamerasTitle(String name) {
    return 'Cameras near $name';
  }

  @override
  String get mapQuakeTapHint =>
      'Tap to show intensities across the region on the map. Use the camera icon for live cameras within 50 km.';

  @override
  String get mapQuakeShowIntensity => 'Show intensities on the map';

  @override
  String get mapQuakeNearbyCameras => 'Live cameras within 50 km';

  @override
  String mapQuakeDepth(int km) {
    return 'Depth about $km km';
  }

  @override
  String get mapQuakeDepthShallow => 'Very shallow';

  @override
  String get mapQuakeBack => 'Back to epicenter list';

  @override
  String mapQuakeIntensityLegend(String place) {
    return 'Intensities: $place';
  }

  @override
  String get mapQuakeIntensityNone =>
      'Regional intensities for this earthquake have not been issued yet.';

  @override
  String get mapQuakeIntensityLoading => 'Loading intensities…';

  @override
  String get mapQuakeIntensityNote =>
      'Zoomed out: one value per region. Zoomed in: per municipality and observation station.';

  @override
  String get bosaiQuakeShowMap => 'Show intensities on the map';

  @override
  String get mapShelterNoticeTitle => 'About the evacuation site layer';

  @override
  String get mapShelterNoticeBody =>
      '- A \"designated emergency evacuation site\" is a place to escape to in order to protect your life from an imminent disaster. A \"designated shelter\" is a facility where you can stay for a period of time (shown with a double ring).\n- Designated emergency evacuation sites are designated for each disaster type, so depending on the type of disaster a site may not be usable.\n- The information is provided by municipalities, so it may not be up to date and some sites may be missing. Check with the relevant municipality for accurate information.';

  @override
  String get mapShelterHazardAll => 'All';

  @override
  String get mapShelterDesignated => 'Designated shelter';

  @override
  String get mapShelterHazardsLabel => 'Applicable disaster types';

  @override
  String get mapOpenRoute => 'See the route in Google Maps';

  @override
  String get mapNearbyCamerasButton => 'Nearby live cameras';

  @override
  String get mapFacilityNoticeTitle =>
      'About the disaster response facility layer';

  @override
  String get mapFacilityNoticeBody =>
      '- This is a collection of \"emergency water supply facilities\", \"stockpile warehouses\" and \"firefighting water facilities\" published as open data by each municipality. Only municipalities that publish the data are included, so coverage is not nationwide.\n- Fire hydrants and fire cisterns are equipment for firefighting and are not for use by the general public.\n- Water supply points are opened at the time of a disaster and may not provide water in normal times.\n- Update timing differs by municipality. Check with each municipality for accurate information.';

  @override
  String mapFacilityOwner(String owner) {
    return 'Provided by: $owner';
  }

  @override
  String get mapFacilityGeocodedNote =>
      'This position is estimated from the address and may differ from the actual location.';

  @override
  String get mapFacilitySourceDataset => 'Source (dataset)';

  @override
  String mapNowcastSpanHours(String value) {
    return '$value hours';
  }

  @override
  String mapNowcastSpanMinutes(int value) {
    return '$value min';
  }

  @override
  String get mapNowcastNow => 'Now (observed)';

  @override
  String get mapNowcastForecastHourly => 'Forecast, hourly precipitation';

  @override
  String get mapNowcastForecast => 'Forecast';

  @override
  String mapNowcastAfter(String span, String kind) {
    return '$span later ($kind)';
  }

  @override
  String mapNowcastBefore(String span) {
    return '$span ago (observed)';
  }

  @override
  String get mapNowcastBackToNow => 'Now';

  @override
  String get mapNowcastNowMarker => '▲ Now';

  @override
  String mapNowcastLast(String label) {
    return '$label (6 hours ahead)';
  }

  @override
  String mapLegendRainRadar(String label) {
    return 'Rain cloud radar $label';
  }

  @override
  String mapLegendRainRadarKind(String label, String kind) {
    return 'Rain cloud radar $label ($kind)';
  }

  @override
  String get mapLegendRainWeak => 'Weak';

  @override
  String mapLegendQuakes(String period, int count) {
    return 'Hypocenters, $period ($count)';
  }

  @override
  String mapLegendIntensity(String value) {
    return 'Intensity $value';
  }

  @override
  String get mapLegendIntensity6Up => '6-lower and above';

  @override
  String mapLegendRain24h(String label) {
    return '24-hour precipitation $label';
  }

  @override
  String mapLegendRain24hZoom(String label) {
    return '24-hour precipitation $label (zoom in for observed values)';
  }

  @override
  String mapLegendLandslide(String title) {
    return '$title (hazard area / special hazard area)';
  }

  @override
  String get mapLegendShelterZoomIn =>
      'Evacuation sites (zoom in to show them)';

  @override
  String mapLegendShelter(int count) {
    return 'Evacuation sites ($count)';
  }

  @override
  String mapLegendShelterCluster(int count) {
    return 'Evacuation sites ($count, grouped)';
  }

  @override
  String mapLegendShelterHazard(String hazard, int count) {
    return 'Evacuation sites for $hazard ($count)';
  }

  @override
  String mapLegendShelterHazardCluster(String hazard, int count) {
    return 'Evacuation sites for $hazard ($count, grouped)';
  }

  @override
  String get mapLegendShelterEmergency =>
      'Designated emergency evacuation site';

  @override
  String get mapLegendShelterDesignated => 'Double ring = designated shelter';

  @override
  String get mapLegendFacilityZoomIn =>
      'Disaster response facilities (zoom in to show them)';

  @override
  String mapLegendFacilityNoData(String message) {
    return 'Disaster response facilities ($message)';
  }

  @override
  String mapLegendFacility(int count) {
    return 'Disaster response facilities ($count)';
  }

  @override
  String mapLegendFacilityCluster(int count) {
    return 'Disaster response facilities ($count, grouped)';
  }

  @override
  String get mapLegendFetchFailed => 'Could not load';

  @override
  String get mapShelterFetchFailed =>
      'Could not load evacuation sites (tap to retry)';

  @override
  String get mapFacilityFetchFailed =>
      'Could not load disaster response facilities (tap to retry)';

  @override
  String mapRainTooltip(String name, String mm) {
    return '$name, 24 h: $mm mm';
  }

  @override
  String get bosaiFetchFailedPull =>
      'Could not load the data (pull down to try again)';

  @override
  String get bosaiTsunamiInfo => 'Tsunami Information';

  @override
  String get bosaiUnknownPlace => 'Unknown';

  @override
  String bosaiFetchFailedDetail(String error) {
    return 'Could not load the data ($error)';
  }

  @override
  String get bosaiTimeJustNow => 'Just now';

  @override
  String bosaiTimeMinutesAgo(int n) {
    return '$n min ago';
  }

  @override
  String bosaiTimeHoursAgo(int n) {
    return '$n h ago';
  }

  @override
  String bosaiTimeMonthDayHour(int month, int day, int hour) {
    return 'Around $month/$day $hour:00';
  }

  @override
  String bosaiQuakeIntensityTitle(String place) {
    return 'Seismic intensity for $place';
  }

  @override
  String bosaiNearbyCamerasTitle(String place) {
    return 'Cameras near $place';
  }

  @override
  String get bosaiQuakeEmpty =>
      'No earthquake information in the last 72 hours';

  @override
  String bosaiQuakeAsOf(String time) {
    return ' (as of $time, newest first)';
  }

  @override
  String bosaiQuakeNote(String at) {
    return 'Source: JMA Earthquake Information (last 72 hours)$at. Tap an earthquake to see live cameras in the municipalities that felt it, or cameras near the hypocenter when no municipal intensities are available.';
  }

  @override
  String get bosaiBadgeTsunami => 'Tsunami';

  @override
  String bosaiBadgeIntensity(String value) {
    return 'Intensity\n$value';
  }

  @override
  String bosaiMuniObserved(int count) {
    return 'Recorded in $count municipalities';
  }

  @override
  String bosaiWarningStaleAt(String time) {
    return 'Could not load the latest information (showing data as of $time)';
  }

  @override
  String bosaiWarningAsOf(String time) {
    return 'As of $time';
  }

  @override
  String get bosaiHeatOffSeason =>
      'Heat Stroke Alerts are not in operation now (they are issued from late April to late October each year)';

  @override
  String bosaiHeatReportAt(int month, int day, String hour) {
    return ' (issued $month/$day $hour:00)';
  }

  @override
  String get bosaiHeatTapHint => 'Tap a prefecture to see its cameras.';

  @override
  String get bosaiHeatNone => 'No Heat Stroke Alert is currently in effect';

  @override
  String get bosaiHeatToday => 'Today';

  @override
  String get bosaiHeatTomorrow => 'Tomorrow';

  @override
  String bosaiHeatPrefCamerasTitle(String pref) {
    return 'Cameras in $pref (Heat Stroke Alert)';
  }

  @override
  String get bosaiWbgtCardTitle => 'Heat index (WBGT) near you';

  @override
  String get bosaiWbgtUnavailable => 'Could not load the data';

  @override
  String bosaiApproxDistance(String value) {
    return 'About $value';
  }

  @override
  String get bosaiWbgtNow => 'Now';

  @override
  String get bosaiWbgtNoCurrent => 'No current reading';

  @override
  String bosaiWbgtLevelAt(String level, String time) {
    return '$level ($time)';
  }

  @override
  String get bosaiWbgtForecast => 'Forecast';

  @override
  String bosaiWbgtHour(int hour) {
    return '$hour:00';
  }

  @override
  String bosaiWbgtNextDayHour(int hour) {
    return '$hour:00 next day';
  }

  @override
  String bosaiWbgtDateHour(int month, int day, int hour) {
    return '$month/$day $hour:00';
  }

  @override
  String get bosaiQuakeMuniNote =>
      'Source: JMA Earthquake Information (strongest intensity first). Tap a municipality to see its cameras. If it has no cameras, cameras near the hypocenter are shown.';

  @override
  String get bosaiEpicenterNearby =>
      'Cameras near the hypocenter (by distance)';

  @override
  String bosaiMuniCodeFallback(String code) {
    return 'Municipality $code';
  }

  @override
  String bosaiPrefEpicenterFallback(String pref) {
    return '$pref · Showing cameras near the hypocenter';
  }

  @override
  String bosaiMuniIntensityCamerasTitle(String name, String intensity) {
    return 'Cameras in $name (seismic intensity $intensity)';
  }

  @override
  String bosaiLiveOnly(int count) {
    return 'Live only ($count)';
  }

  @override
  String get bosaiMuniFallbackNote =>
      'No cameras match this municipality, so all cameras in the prefecture are shown';

  @override
  String get bosaiPrefNoCameras => 'No cameras in this prefecture';

  @override
  String get bosaiNoLiveCameras => 'No live-streaming cameras';

  @override
  String get bosaiNoCamerasWithin50km => 'No cameras within 50 km';

  @override
  String get tipTitle => 'Support the developer';

  @override
  String get tipIntro =>
      'This app is developed and run by one person. Your support helps with researching and adding cameras, keeping the monitoring server running, and supporting weather data, and it encourages continued updates. Support is optional. It does not unlock any features; the only difference is that, as a thank-you, ads are hidden for a while.';

  @override
  String get tipCoffeeTitle => 'A canned coffee break';

  @override
  String get tipCoffeeSubtitle =>
      'Give a canned coffee for a break between coding sessions';

  @override
  String get tipSweetsTitle => 'Sweets for a sugar boost';

  @override
  String get tipSweetsSubtitle =>
      'Support sweets and cafe time for focused coding';

  @override
  String get tipLunchTitle => 'Lunch to boost development';

  @override
  String get tipLunchSubtitle =>
      'Treat the developer to a hearty lunch for the next new feature';

  @override
  String get tipDevToolsTitle => 'Support development tool costs';

  @override
  String get tipDevToolsSubtitle =>
      'Support the services used for camera research and server monitoring';

  @override
  String get tipPreparing =>
      'The support options are not ready yet. Please try again later.';

  @override
  String get tipUnavailable =>
      'In-app purchases are not available on this device.';

  @override
  String get tipPurchaseStartFailed => 'Could not start the purchase';

  @override
  String get tipThanks =>
      'Thank you for your support! It really encourages development.';

  @override
  String tipPurchaseFailed(String error) {
    return 'Could not complete the purchase ($error)';
  }

  @override
  String get tipAdFreeTitle => 'A thank-you for your support';

  @override
  String get tipAdFreeIntro =>
      'Your support is a tip to the developer, not a purchase of ad removal. As a small thank-you, the app hides its ads for a while after you support it.';

  @override
  String tipAdFreeTier(int months, String perMonth) {
    return 'Thank-you: no ads for $months months ($perMonth per month)';
  }

  @override
  String tipAdFreeActive(String date) {
    return 'Ad-free thank-you period: until $date';
  }

  @override
  String tipAdFreeThanks(String date) {
    return 'Thank you for your support! As a thank-you, no ads will be shown until $date.';
  }

  @override
  String get tipAdFreeNote =>
      'The thank-you period is stored on this device only and is not carried over when you reinstall or change phones. Supporting again during the period adds to the remaining time.';

  @override
  String settingsSupportAdFree(String date) {
    return 'Ad-free thank-you: until $date';
  }

  @override
  String get tipUnknownError => 'Unknown error';

  @override
  String get tipNoticeTitle => 'Before you purchase';

  @override
  String tipNoticeBody(String store, String vendor) {
    return 'Support is processed as a $store in-app purchase (refunds follow $vendor\'s policy).';
  }

  @override
  String get tipEula => 'EULA (Apple Standard License Agreement)';

  @override
  String settingsDiagCrashRecords(int count, String name) {
    return 'Records: $count\nLatest: $name';
  }

  @override
  String get settingsDiagKindCrash => 'Crash';

  @override
  String get settingsDiagKindHang => 'Hang';

  @override
  String get settingsDiagKindCpu => 'CPU exception';

  @override
  String get settingsDiagKindDiskWrite => 'Disk write exception';

  @override
  String settingsDiagCrashKinds(String kinds) {
    return 'Type: $kinds';
  }

  @override
  String settingsDiagReadError(String error) {
    return 'Read error: $error';
  }

  @override
  String get settingsDiagFetchFailed => 'Failed to obtain';

  @override
  String get settingsDiagNotAcquired => 'Not obtained (null)';

  @override
  String settingsDiagAcquired(String prefix) {
    return 'Obtained ($prefix…)';
  }

  @override
  String settingsDiagError(String error) {
    return 'Error: $error';
  }

  @override
  String get stockpileTitle => 'Emergency stockpile';

  @override
  String get stockpileEntryTitle => 'Emergency stockpile checklist';

  @override
  String get stockpileEntrySubtitle =>
      'Work out what your household needs and tick off what you have';

  @override
  String get stockpileBosaiLink =>
      'Is your stockpile enough? Open the checklist';

  @override
  String get stockpileHouseholdTitle => 'People in your household';

  @override
  String get stockpileAdults => 'Adults';

  @override
  String get stockpileChildren => 'Children';

  @override
  String get stockpileDaysLabel => 'Days to cover';

  @override
  String stockpileDaysValue(int days) {
    return '$days days';
  }

  @override
  String get stockpileSummaryTitle => 'What you need';

  @override
  String stockpileSummaryWater(int liters) {
    return 'Water $liters L';
  }

  @override
  String stockpileSummaryMeals(int meals) {
    return 'Food $meals meals';
  }

  @override
  String get stockpileSummaryNote =>
      'Based on Japanese government guidance: 3 L of water and 3 meals per person per day';

  @override
  String get stockpileSourceMaff => 'MAFF – Household Food Stockpiling Portal';

  @override
  String get stockpileSourceCao => 'Cabinet Office – Disaster Management';

  @override
  String stockpileProgress(int done, int total) {
    return '$done of $total done';
  }

  @override
  String stockpileRequired(String quantity, String unit) {
    return 'Need $quantity $unit';
  }

  @override
  String get stockpileSearchButton => 'Shop';

  @override
  String get stockpileExpirySet => 'Set expiry date';

  @override
  String stockpileExpiryOn(String date) {
    return 'Expires $date';
  }

  @override
  String get stockpileExpirySoon => 'Expiring soon';

  @override
  String get stockpileExpired => 'Expired';

  @override
  String get stockpileExpiryClear => 'Clear date';

  @override
  String get stockpileAddItem => 'Add an item';

  @override
  String get stockpileItemNameLabel => 'Item name';

  @override
  String get stockpileItemQuantityLabel => 'Quantity';

  @override
  String get stockpileItemCategoryLabel => 'Category';

  @override
  String get stockpileDeleteItem => 'Remove item';

  @override
  String get stockpileMarkPrepared => 'Prepared';

  @override
  String get stockpileSectionExpiry => 'Expiry date';

  @override
  String get stockpileItemTapHint =>
      'Tap an item to set its expiry date and see tips and where to buy';

  @override
  String get stockpileOfficialSite => 'Official site';

  @override
  String get stockpileInfants => 'Infants (formula, diapers)';

  @override
  String stockpileNotifyExpiryBodyMany(String names, String date) {
    return '$names expire soon ($date)';
  }

  @override
  String stockpileNotifyMoreItems(int count) {
    return 'and $count more';
  }

  @override
  String get stockpileNotifyNameSeparator => ', ';

  @override
  String stockpileDeleted(String item) {
    return 'Removed “$item”';
  }

  @override
  String get stockpileUndo => 'Undo';

  @override
  String get stockpileReset => 'Reset the list';

  @override
  String get stockpileResetConfirm =>
      'This clears all ticks, expiry dates and items you added. Continue?';

  @override
  String get stockpileSectionReminder => 'Reminders';

  @override
  String get stockpileExpiryReminder => 'Remind me a month before expiry';

  @override
  String get stockpileExpiryReminderSubtitle =>
      'Your device notifies you at 9 a.m. one month before each date you set';

  @override
  String get stockpileInspectionReminder => 'Remind me on check-up days';

  @override
  String get stockpileInspectionReminderSubtitle =>
      '9 a.m. on 11 March and 1 September (Disaster Prevention Day)';

  @override
  String get stockpileNotifyDenied =>
      'Notifications are turned off. Allow them in the Settings app';

  @override
  String get stockpileNotifyTitle => 'Stockpile check';

  @override
  String stockpileNotifyExpiryBody(String item, String date) {
    return '“$item” expires soon ($date)';
  }

  @override
  String get stockpileNotifyInspectionBody =>
      'Time to check the dates and amounts in your stockpile';

  @override
  String get stockpileGuideWhy => 'How to choose';

  @override
  String get stockpileGuideProducts => 'Example products';

  @override
  String get stockpileGuideProductsNote =>
      'Tap to search partner shops for the product (↗ at the end of the row opens the manufacturer’s page). Check availability and price at each shop.';

  @override
  String get stockpileGuideSearch => 'Find products';

  @override
  String stockpileGuideSearchAt(String shop) {
    return 'Search on $shop';
  }

  @override
  String get stockpileGuideSources => 'Sources';

  @override
  String get stockpileDisclaimer =>
      'These amounts are guidance figures. Adjust them to suit your household.';

  @override
  String get stockpileCatWaterFood => 'Water & food';

  @override
  String get stockpileCatLightPower => 'Light & power';

  @override
  String get stockpileCatSanitation => 'Sanitation';

  @override
  String get stockpileCatFirstAid => 'First aid & health';

  @override
  String get stockpileCatEvacuation => 'For evacuation';

  @override
  String get stockpileCatValuables => 'Valuables & documents';

  @override
  String get stockpileUnitLiter => 'L';

  @override
  String get stockpileUnitMeal => 'meals';

  @override
  String get stockpileUnitPiece => 'pcs';

  @override
  String get stockpileUnitSheet => 'pcs';

  @override
  String get stockpileUnitRoll => 'rolls';

  @override
  String get stockpileUnitPair => 'pairs';

  @override
  String get stockpileUnitPack => 'packs';

  @override
  String get stockpileUnitTimes => 'uses';

  @override
  String get stockpileUnitDays => 'days';

  @override
  String get stockpileUnitSet => 'set';

  @override
  String get stockpileItemWater => 'Bottled water';

  @override
  String get stockpileItemStapleFood => 'Staple food';

  @override
  String get stockpileItemRetortFood => 'Retort pouch meals';

  @override
  String get stockpileItemCannedFood => 'Canned food';

  @override
  String get stockpileItemBabyFormula => 'Baby formula';

  @override
  String get stockpileItemFlashlight => 'Flashlight';

  @override
  String get stockpileItemBatteries => 'Batteries';

  @override
  String get stockpileItemPowerBank => 'Power bank';

  @override
  String get stockpileItemRadio => 'Portable radio';

  @override
  String get stockpileItemPortableToilet => 'Portable toilet';

  @override
  String get stockpileItemToiletPaper => 'Toilet paper';

  @override
  String get stockpileItemWetWipes => 'Wet wipes';

  @override
  String get stockpileItemGarbageBags => 'Bin bags';

  @override
  String get stockpileItemDiapers => 'Nappies';

  @override
  String get stockpileItemFirstAidKit => 'First aid kit';

  @override
  String get stockpileItemMedicine => 'Regular medication';

  @override
  String get stockpileItemMask => 'Face masks';

  @override
  String get stockpileItemDisinfectant => 'Disinfectant';

  @override
  String get stockpileItemBackpack => 'Emergency backpack';

  @override
  String get stockpileItemBlanket => 'Emergency blanket';

  @override
  String get stockpileItemGloves => 'Work gloves';

  @override
  String get stockpileItemRope => 'Rope';

  @override
  String get stockpileItemCash => 'Cash (incl. coins)';

  @override
  String get stockpileItemIdCopy => 'Copy of your ID';

  @override
  String get stockpileItemContactMemo => 'Contact list';

  @override
  String get stockpileItemCable => 'Charging cable';

  @override
  String get stockpileChooseShop => 'Choose a shop';

  @override
  String get xAccountsTitle => 'Official disaster accounts on X';

  @override
  String get xAccountsIntro =>
      'Disaster information accounts run by prefectures and national agencies. Their official status was verified on each agency\'s website. Tapping opens X in an external browser. Always check who operates the account.';

  @override
  String get xAccountsBosaiLink => 'See official disaster accounts on X';

  @override
  String xAccountsDetailLink(String pref) {
    return 'Disaster accounts for $pref (X)';
  }

  @override
  String get xAccountsSectionPrefectures => 'Prefectures';

  @override
  String get xAccountsSectionNational => 'National agencies';

  @override
  String get xAccountsSectionMunicipalities => 'Municipalities';

  @override
  String get xAccountsSectionArea => 'This area';

  @override
  String get xAccountsSectionAll => 'All';

  @override
  String get xAccountsEmpty => 'Could not load the list';

  @override
  String get xAccountsNotDedicated => 'General account (not disaster-only)';

  @override
  String get xAccountsTypeOfficial => 'Local government (official)';

  @override
  String get xAccountsTypeGovRelated => 'Local government facility';

  @override
  String get xAccountsTypeNational => 'National agency (official)';

  @override
  String get xAccountsTypeCompany => 'Private company';

  @override
  String get xAccountsTypeOrganization => 'Organization';

  @override
  String get xAccountsTypeIndividual => 'Individual';

  @override
  String get xAccountsTypeOtherArea => 'Other municipality';

  @override
  String get xAccountsTypeUnknown => 'Operator unknown';

  @override
  String detailNotUpdatingSince(String date) {
    return 'Image not updated since $date';
  }

  @override
  String get mapLayerUnderpassTitle => 'Road & underpass flooding';

  @override
  String get mapLayerUnderpassSubtitle =>
      'Sensor-based passable / caution / closed (Chiba, Saitama, Kashiwa, Hiratsuka, Shizuoka, Kakegawa, Shizuoka Pref., Fukui Pref., Hyogo Pref., Kakogawa, Takamatsu, Sasebo)';

  @override
  String mapLegendUnderpass(int n) {
    return 'Road & underpass flooding ($n sites)';
  }

  @override
  String mapLegendUnderpassSources(int n) {
    return 'Flood sensors from $n municipal sources. Open the source list';
  }

  @override
  String get underpassLevel0 => 'Passable';

  @override
  String get underpassLevel1 => 'Caution';

  @override
  String get underpassLevel2 => 'Closed / flooded';

  @override
  String get underpassLevelUnknown => 'Unknown';

  @override
  String underpassUpdated(String at) {
    return 'Source updated: $at';
  }

  @override
  String get underpassOpenSource => 'Open the source page';

  @override
  String get underpassNotice =>
      'Sensor status only, not video. Follow the road signs and traffic controls on site.';

  @override
  String situationUnderpass(String source, String names, String label) {
    return '$source: $names $label';
  }

  @override
  String get mapLayerUnderpassNone => 'No flooding status data';

  @override
  String get mapLayerRoadRegulationTitle =>
      'Road closures (disaster / weather)';

  @override
  String get mapLayerRoadRegulationSubtitle =>
      'Closures and restrictions excluding construction, from MLIT\'s road information system (national routes, expressways, some prefectural roads)';

  @override
  String mapLegendRoadRegulation(int n) {
    return 'Road closures ($n)';
  }

  @override
  String get roadRegulationLevel2 => 'Closed';

  @override
  String get roadRegulationLevel1 => 'Lane / one-way restriction';

  @override
  String roadRegulationSection(String section) {
    return 'Section: $section';
  }

  @override
  String roadRegulationSince(String at) {
    return 'Since: $at';
  }

  @override
  String get roadRegulationNotice =>
      'Regulation data from MLIT\'s road information system (construction excluded). Follow on-site signs and traffic information for the latest status.';

  @override
  String get roadRegulationOpenSource => 'Open the road information system';

  @override
  String get mapLayerRoadRegulationNone => 'No road regulation data';

  @override
  String get mapLayerRoadClosuresTitle => 'Road closures & restrictions';

  @override
  String get mapLayerRoadClosuresSubtitle =>
      'Colored by cause: municipal flood sensors plus MLIT regulations (construction excluded)';

  @override
  String mapLegendRoadClosures(int n) {
    return 'Road closures & restrictions ($n)';
  }

  @override
  String get closureCauseFlood => 'Flooding';

  @override
  String get closureCauseLandslide => 'Landslide';

  @override
  String get closureCauseSnow => 'Snow';

  @override
  String get closureCauseWeather => 'Weather';

  @override
  String get closureCauseOther => 'Other';

  @override
  String get closureFilterAll => 'All';

  @override
  String get closureLegendNote =>
      'Filled = closed / outlined = restricted / small dot = sensor normal';

  @override
  String get closureClosed => 'Closed';

  @override
  String get closureRestricted => 'Restricted';

  @override
  String get closureNormal => 'Passable (sensor normal)';

  @override
  String get mapLayerRoadClosuresNone => 'No closure data';

  @override
  String get mapLayerTyphoonTitle => 'Typhoon';

  @override
  String get mapLayerTyphoonSubtitle =>
      'Forecast track, probability circles, storm warning area';

  @override
  String get mapLayerTyphoonNone =>
      'No typhoon or tropical depression is currently active';

  @override
  String get mapLegendTyphoonTrack => 'Track';

  @override
  String get mapLegendTyphoonForecast => 'Forecast';

  @override
  String get mapLegendTyphoonCircle => 'Probability circle';

  @override
  String get mapLegendTyphoonStorm => 'Storm area / storm warning area';

  @override
  String get mapLegendTyphoonGale => 'Area of 30kt winds or more';

  @override
  String get mapTyphoonAll => 'All';

  @override
  String typhoonNameNumber(int n) {
    return 'Typhoon No. $n';
  }

  @override
  String get typhoonNameTd => 'Tropical Cyclone (expected to become a typhoon)';

  @override
  String typhoonIntensity(String intensity) {
    return '$intensity';
  }

  @override
  String get typhoonIntensityStrong => 'Strong';

  @override
  String get typhoonIntensityVeryStrong => 'Very strong';

  @override
  String get typhoonIntensityViolent => 'Violent';

  @override
  String bosaiTyphoonNow(String location, String pressure, String wind) {
    return 'Near $location · $pressure hPa · max wind $wind m/s';
  }

  @override
  String bosaiTyphoonMoving(String course, String speed, String time) {
    return 'Moving $course at $speed km/h · as of $time';
  }

  @override
  String get bosaiTyphoonShowMap => 'Show track on map';

  @override
  String get bosaiTyphoonCamerasNow => 'Cameras near current position';

  @override
  String bosaiTyphoonCamerasAt(int hours) {
    return 'Cameras in the area approached in $hours h';
  }

  @override
  String bosaiTyphoonCamerasTitle(String name, int hours) {
    return '$name: cameras near the $hours h position';
  }

  @override
  String get bosaiNoCamerasNearby => 'No cameras nearby';

  @override
  String get bosaiFloodSectionTitle =>
      'Flood Warnings and Advisories for designated rivers';

  @override
  String bosaiFloodLevel(int n) {
    return 'Level $n';
  }

  @override
  String get bosaiFloodKindCaution =>
      'Information to call attention to flooding';

  @override
  String get bosaiFloodKindWarning =>
      'Information to provide a warning on flooding';

  @override
  String get bosaiFloodKindDanger => 'Information on potential flood hazards';

  @override
  String get bosaiFloodKindOccurred => 'Information on flooding';

  @override
  String bosaiFloodIssuedAt(String time) {
    return 'Issued $time';
  }

  @override
  String bosaiRiverCamerasTitle(String river) {
    return 'Cameras on $river';
  }

  @override
  String get bosaiRiverNoCameras => 'No cameras are registered for this river';

  @override
  String bosaiRiverPrefCameras(String pref) {
    return 'See cameras in $pref';
  }

  @override
  String get mapRouteTooltip => 'Cameras along a route';

  @override
  String get mapRouteMenu => 'Cameras along a route';

  @override
  String get routeSheetSubtitle =>
      'Enter a start and a destination to show only cameras near the route';

  @override
  String get routeOrigin => 'Start (address or place)';

  @override
  String get routeDestination => 'Destination (address or place)';

  @override
  String get routeUseCurrentLocation => 'Current location';

  @override
  String get routeWidthLabel => 'Distance from the road';

  @override
  String get routeToHere => 'Route here';

  @override
  String get routeSearch => 'Find route';

  @override
  String get routeNotAvailable => 'Route search is not available right now';

  @override
  String routePlaceNotFound(String query) {
    return 'Could not find \"$query\"';
  }

  @override
  String get routeNotFound => 'No route found';

  @override
  String routeBanner(int count, String km) {
    return '$count cameras along route · approx. $km km';
  }

  @override
  String get routeClear => 'Clear';

  @override
  String get routeListTitle => 'Cameras along the route (from start)';

  @override
  String routeAlongKm(String km) {
    return '$km km from start';
  }

  @override
  String get routeNoCameras => 'No cameras near this route';

  @override
  String get routeDisclaimer =>
      'The route is for reference only. Do not operate while driving.';

  @override
  String get mapLayerSnowDepthTitle => 'Snow depth';

  @override
  String get mapLayerSnowDepthSubtitle =>
      'JMA analysed snow depth (hourly, winter)';

  @override
  String get mapLayerSnowfall24hTitle => '24-hour snowfall';

  @override
  String get mapLayerSnowfall24hSubtitle =>
      'JMA analysed snowfall in the past 24 hours (winter)';

  @override
  String mapLegendSnowDepth(String time) {
    return 'Snow depth $time (cm)';
  }

  @override
  String mapLegendSnowfall24h(String time) {
    return '24-hour snowfall $time (cm)';
  }

  @override
  String get situationTitle => 'Happening now';

  @override
  String situationCount(int n) {
    return '$n items';
  }

  @override
  String situationButtonLabel(int count) {
    return '$count alerts';
  }

  @override
  String situationSpecial(String prefs) {
    return 'Emergency warning: $prefs';
  }

  @override
  String situationDanger(String prefs) {
    return 'Danger warning (alert level 4): $prefs';
  }

  @override
  String situationTyphoon(String name, String location) {
    return '$name near $location';
  }

  @override
  String situationFlood(String river, String kind) {
    return 'Flood forecast: $river $kind';
  }

  @override
  String situationQuake(String intensity, String place, String time) {
    return 'Earthquake, intensity $intensity, $place ($time)';
  }

  @override
  String situationMore(int n) {
    return '+$n more';
  }

  @override
  String get situationSource => 'Source: JMA · tap for details';

  @override
  String routePickPlaceTitle(String query) {
    return 'Matches for “$query”';
  }

  @override
  String routeCandidateCamera(String name, String pref) {
    return '$name (camera, $pref)';
  }

  @override
  String get bosaiTabSnow => 'Snow';

  @override
  String get bosaiSnowNone => 'No station is currently observing snow cover';

  @override
  String get bosaiSnowUnavailable =>
      'Snow depth observations could not be loaded';

  @override
  String bosaiSnowObservedAt(int month, int day, String hour, String minute) {
    return ' (observed $month/$day $hour:$minute)';
  }

  @override
  String get bosaiSnowDisclaimer =>
      'Values are from AMeDAS stations and road administrators\' stations, and may differ from snow cover across the area.';

  @override
  String get bosaiSnowTapHint =>
      'Tap a prefecture to see stations by municipality.';

  @override
  String bosaiSnowPrefSummary(int cm, String station, int n) {
    return 'Deepest $cm cm ($station) · $n stations';
  }

  @override
  String bosaiSnowDepthCm(int cm) {
    return 'Snow depth $cm cm';
  }

  @override
  String bosaiSnow24hCm(int cm) {
    return '24-h snowfall $cm cm';
  }

  @override
  String get bosaiSnowNearbyTitle => 'Snow depth near you';

  @override
  String get bosaiSnowNoSnowAtPoint => 'No snow cover';

  @override
  String get bosaiSnowNoData => 'No data';

  @override
  String get bosaiSnowMuniCameras => 'See cameras in this municipality';

  @override
  String bosaiSnowPrefCamerasTitle(String pref) {
    return 'Cameras in $pref (snow)';
  }

  @override
  String get mapLayerOldMapTitle => 'Old maps (Konjaku Map)';

  @override
  String get mapLayerOldMapSubtitle =>
      'Compare topographic maps from the 1890s onward with today (59 areas)';

  @override
  String mapLegendOldMap(String region, String era) {
    return '$region map, $era';
  }

  @override
  String get mapOldMapNoRegion =>
      'No old map for this place (move to a covered area)';

  @override
  String get mapOldMapCompareVertical => 'Compare left/right';

  @override
  String get mapOldMapCompareHorizontal => 'Compare top/bottom';

  @override
  String get mapOldMapCompareOpacity => 'Compare by opacity';

  @override
  String get mapOldMapOldSide => 'Then';

  @override
  String get mapOldMapNewSide => 'Now';

  @override
  String mapOldMapEraRange(int start, int end) {
    return '$start–$end';
  }

  @override
  String mapOldMapEraSingle(int year) {
    return '$year';
  }

  @override
  String get mapOldMapNoticeTitle => 'About old maps';

  @override
  String get mapOldMapNoticeBody =>
      '- Old topographic maps from \"Konjaku Map on the web\" are overlaid on today\'s map. Drag the handle on the divider to compare then and now\n- Old maps can be offset by tens of meters or more in some places\n- Use this as a guide to where rivers and the sea used to be. For safety decisions, also check hazard maps and municipal information';

  @override
  String get oldMapDisclaimer =>
      'Old maps may be offset. A guide to how the land was formed';

  @override
  String get settingsKjmap => 'Konjaku Map on the web (old maps)';

  @override
  String get settingsKjmapNote =>
      'Time-series topographic map viewer ((C) Kenji Tani). Source of the old maps layer';

  @override
  String get waterLevelTitle => 'Water level';

  @override
  String waterLevelStation(String name, int dist) {
    return 'Station: $name (about $dist m from the camera)';
  }

  @override
  String waterLevelLatest(String value, String time) {
    return '$value m (as of $time)';
  }

  @override
  String get waterLevelLoading => 'Loading water level…';

  @override
  String get waterLevelNoData => 'Water level data is unavailable';

  @override
  String get waterLevelLast48h => 'Water level, last 48 hours';

  @override
  String get waterLevelForecast => 'Forecast';

  @override
  String get waterLevelRsrv => 'Standby level for flood fighting';

  @override
  String get waterLevelWarn => 'Flood advisory level';

  @override
  String get waterLevelSpcl => 'Evacuation decision level';

  @override
  String get waterLevelDng => 'Flood danger level';

  @override
  String get waterLevelSource =>
      'Source: MLIT River Disaster Prevention Information';

  @override
  String get waterLevelOpenSite => 'Open on the MLIT site';

  @override
  String get waterLevelNote =>
      'Water levels are for reference only. Follow evacuation information from your municipality.';

  @override
  String get waterLevelElevationNote =>
      'This station reports water level as elevation above sea level.';

  @override
  String get settingsDataSaver => 'Data saver mode';

  @override
  String get settingsDataSaverSubtitle =>
      'Stops automatic image refresh and list thumbnails to reduce data use. In Auto, it turns on when your device\'s data saver is enabled or when you are in an area under a Special Warning.';

  @override
  String get settingsDataSaverAuto => 'Auto';

  @override
  String get settingsDataSaverOn => 'Always on';

  @override
  String get settingsDataSaverOff => 'Always off';

  @override
  String get detailDataSaverChip => 'Data saver on (auto-refresh off)';

  @override
  String get detailDataSaverTapToPlay => 'Tap to play';

  @override
  String waveTitle(String area) {
    return 'Wave forecast ($area)';
  }

  @override
  String get waveDayToday => 'Today';

  @override
  String get waveDayTomorrow => 'Tomorrow';

  @override
  String get waveDayAfter => 'Day after';

  @override
  String waveMeters(String value) {
    return '$value m';
  }

  @override
  String waveUnder(String value) {
    return 'Under $value m';
  }

  @override
  String waveThen(String a, String b) {
    return '$a → $b';
  }

  @override
  String waveSometimes(String a, String b) {
    return '$a, at times $b';
  }

  @override
  String waveTemporarily(String a, String b) {
    return '$a, briefly $b';
  }

  @override
  String waveSwell(String text) {
    return '$text (with sea swell)';
  }

  @override
  String waveException(String place, String text) {
    return 'However, $place: $text';
  }

  @override
  String waveRaw(String raw) {
    return '$raw (Japanese)';
  }

  @override
  String get waveSource => 'Source: JMA \"Weather Forecast\"';

  @override
  String get waveNote =>
      'Before going out to sea, check the latest weather and sea conditions and judge by the situation on site.';

  @override
  String waveTideTitle(String area) {
    return 'Waves and tide level ($area)';
  }

  @override
  String get tideTitle => 'Tide level';

  @override
  String tideStation(String name, String km) {
    return 'Tide level: $name (about $km km from the camera)';
  }

  @override
  String tideNow(String value, String time) {
    return 'Now $value cm ($time)';
  }

  @override
  String get tideRising => '↑ Rising tide';

  @override
  String get tideFalling => '↓ Falling tide';

  @override
  String tideHighToday(String list) {
    return 'High tide today $list';
  }

  @override
  String tideLowToday(String list) {
    return 'Low tide today $list';
  }

  @override
  String tideItem(String time, String value) {
    return '$time $value cm';
  }

  @override
  String get tideAstroNote =>
      'High and low tide times and heights are astronomical tide predictions; actual levels change with the weather.';

  @override
  String get tideDatum =>
      'Tide level is the height above Tokyo Bay mean sea level (T.P.).';

  @override
  String get tideDerived =>
      'High/low tides and rising/falling are calculated by the app from JMA data.';

  @override
  String get tideSource => 'Source: JMA \"Tide Level Observations\"';

  @override
  String get pwTitle => 'Weather at this location';

  @override
  String get pwSourceShort => 'JMA';

  @override
  String pwObsTime(String time) {
    return 'As of $time';
  }

  @override
  String pwNearStation(String name, String km) {
    return 'Nearest station: $name ($km km)';
  }

  @override
  String pwWindNow(String dir, String v) {
    return 'Wind $dir $v m/s';
  }

  @override
  String pwPrecipNow(String v) {
    return 'Rain $v mm/h';
  }

  @override
  String pwHumidityNow(String v) {
    return 'Humidity $v%';
  }

  @override
  String get pwRowRain => 'Precip.';

  @override
  String get pwRowPop => 'Chance';

  @override
  String get pwCalm => 'Calm';

  @override
  String get pwDir1 => 'NNE';

  @override
  String get pwDir2 => 'NE';

  @override
  String get pwDir3 => 'ENE';

  @override
  String get pwDir4 => 'E';

  @override
  String get pwDir5 => 'ESE';

  @override
  String get pwDir6 => 'SE';

  @override
  String get pwDir7 => 'SSE';

  @override
  String get pwDir8 => 'S';

  @override
  String get pwDir9 => 'SSW';

  @override
  String get pwDir10 => 'SW';

  @override
  String get pwDir11 => 'WSW';

  @override
  String get pwDir12 => 'W';

  @override
  String get pwDir13 => 'WNW';

  @override
  String get pwDir14 => 'NW';

  @override
  String get pwDir15 => 'NNW';

  @override
  String get pwDir16 => 'N';

  @override
  String pwRepTemp(String name) {
    return 'Temperatures are for the representative point $name';
  }

  @override
  String pwWeekNote(String area, String station) {
    return 'Weekly: forecast for $area; temperatures for $station';
  }

  @override
  String pwWeekNoteArea(String area) {
    return 'Weekly: forecast for $area';
  }

  @override
  String pwWeekNoteNear(String area, String near, String station) {
    return 'Weekly: forecast for $area; temperatures for $near today and tomorrow, then $station';
  }

  @override
  String get pwSource =>
      'Source: JMA website (Weather Distribution Forecast, Regional Time Series Forecast, Prefectural Forecast, AMeDAS). Weather icons: Meteocons (Bas Milius, MIT).';

  @override
  String pwIssued(String time) {
    return 'Issued $time';
  }

  @override
  String get pwWeekday1 => 'Mon';

  @override
  String get pwWeekday2 => 'Tue';

  @override
  String get pwWeekday3 => 'Wed';

  @override
  String get pwWeekday4 => 'Thu';

  @override
  String get pwWeekday5 => 'Fri';

  @override
  String get pwWeekday6 => 'Sat';

  @override
  String get pwWeekday7 => 'Sun';

  @override
  String pwHour(String h) {
    return '$h:00';
  }

  @override
  String get pwLevel5 => 'Emergency Warning';

  @override
  String get pwLevel4 => 'Urgent Warning';

  @override
  String get pwLevel3 => 'Warning';

  @override
  String get pwLevel2 => 'Advisory';

  @override
  String pwWarnBadge(String name, String n) {
    return '$name (Lv.$n)';
  }

  @override
  String pwWarnSheetTitle(String city) {
    return 'Warnings and advisories: $city';
  }

  @override
  String get pwWarnOpenTab => 'View in the Disaster tab';

  @override
  String get adRemoveLink => 'Support to remove ads';

  @override
  String get detailSupportNote =>
      'This app is built and run by one independent developer.';

  @override
  String get stockpileIntroBody =>
      'After a major disaster, power, water and deliveries can stop, and it may take several days for help to arrive. The Japanese government recommends keeping supplies for at least 3 days, ideally a week.';

  @override
  String get stockpileIntroStep1 =>
      'Enter your household size and the number of days to see how much you need';

  @override
  String get stockpileIntroStep2 =>
      'Check off what you already have to see what is missing';

  @override
  String get stockpileIntroStep3 =>
      'Set expiry dates and we will remind you before they pass';

  @override
  String get stockpileIntroCta => 'Start by checking your water and food.';

  @override
  String get catalogLoading => 'Loading camera data…';

  @override
  String get catalogLoadFailed =>
      'Couldn\'t load camera data. Check your connection and try again.';

  @override
  String get tsunamiCamerasTitle => 'Cameras on the affected coasts';

  @override
  String get tsunamiCamerasNote =>
      'Cameras near the coasts covered by the announcement. A marine threat is present. Stay away from the coast and rivers.';

  @override
  String get tsunamiAreaNoCameras => 'No cameras near the coast in this region';

  @override
  String get tsunamiNoTargets => 'No regions are currently covered';

  @override
  String get tsunamiKindMajor => 'Major Tsunami Warning';

  @override
  String get tsunamiKindWarning => 'Tsunami Warning';

  @override
  String get tsunamiKindAdvisory => 'Tsunami Advisory';

  @override
  String get tsunamiKindForecast =>
      'Tsunami Forecast (Slight sea-level change)';

  @override
  String tsunamiExpectedHeight(String height) {
    return 'Estimated maximum tsunami height: $height';
  }

  @override
  String tsunamiHeightM(String h) {
    return '$h m';
  }

  @override
  String tsunamiHeightUnder(String h) {
    return 'Under $h m';
  }

  @override
  String tsunamiHeightOver(String h) {
    return 'Over $h m';
  }

  @override
  String get tsunamiHeightHuge => 'Huge';

  @override
  String get tsunamiHeightHigh => 'High';

  @override
  String tsunamiFromCoast(String km) {
    return '$km km from the coast';
  }

  @override
  String wvTitle(String area) {
    return 'Weather reports ($area)';
  }

  @override
  String wvNowCount(int n) {
    return 'Now: $n';
  }

  @override
  String wvMuniCount(String name, int n) {
    return '$name: $n';
  }

  @override
  String get wvEmpty => 'No reports yet. What\'s the weather now?';

  @override
  String get wvNow => 'Now';

  @override
  String get wvFailed => 'Couldn\'t send your report';

  @override
  String wvVoteFor(String kind) {
    return 'Report $kind';
  }

  @override
  String get wvSun => 'Sunny';

  @override
  String get wvCloud => 'Cloudy';

  @override
  String get wvRain => 'Rain';

  @override
  String get wvSnow => 'Snow';

  @override
  String get wvThunder => 'Thunder';

  @override
  String get wvEmptyOther => 'No reports in this area yet';

  @override
  String wvHourCount(int h, int n) {
    return '$h:00–$h:59: $n';
  }

  @override
  String get wvBackToHere => 'My area';

  @override
  String wvNation(int n) {
    return 'Nationwide, last 6 hours: $n';
  }
}
