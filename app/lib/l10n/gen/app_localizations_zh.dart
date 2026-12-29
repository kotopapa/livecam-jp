// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Japan Live Camera Map';

  @override
  String get commonClose => '关闭';

  @override
  String get commonCancel => '取消';

  @override
  String get commonOk => '确定';

  @override
  String get commonNext => '下一步';

  @override
  String get commonSkip => '跳过';

  @override
  String get commonCopy => '复制';

  @override
  String get commonShare => '分享';

  @override
  String get commonRetry => '重试';

  @override
  String get commonOpenInSafari => '用 Safari 打开';

  @override
  String get commonSource => '出处';

  @override
  String commonCameraCount(int count) {
    return '$count台';
  }

  @override
  String get legalJapaneseAuthoritative => '以本日语版为正式文本，翻译仅供参考。';

  @override
  String get languageLabel => '语言';

  @override
  String get languageSettingTitle => '语言 / 言語';

  @override
  String get languageNameJa => '日本語（日语）';

  @override
  String get languageNameJaHira => 'やさしい日本語（简明日语）';

  @override
  String get languageNameEn => 'English（英语）';

  @override
  String get languageFollowSystem => '跟随系统设置';

  @override
  String get languageChooseTitle => '选择语言';

  @override
  String get tabMap => '地图';

  @override
  String get tabList => '列表';

  @override
  String get tabBosai => '灾害速报';

  @override
  String get tabFavorites => '收藏';

  @override
  String get tabStockpile => '备灾';

  @override
  String get tabSettings => '设置';

  @override
  String get onboardingTitle1 => '在地图上快速查找';

  @override
  String onboardingBody1(String count) {
    return '全国超过$count台实时摄像头显示在地图上，按河川、道路、海岸等类别用颜色区分。';
  }

  @override
  String get onboardingTitle2 => '无法显示的摄像头自动隐藏';

  @override
  String get onboardingBody2 => '系统会定期自动检查，无法获取画面的摄像头将从地图上移除。画面的获取时间一定会显示。';

  @override
  String get onboardingTitle3 => '明确标注出处与许可';

  @override
  String get onboardingBody3 => '所有画面都与提供方的名称一并显示。画面的权利归各提供方所有。';

  @override
  String get onboardingNotifyOptIn => '接收灾害通知';

  @override
  String get onboardingNotifyOptInDetail =>
      '当发生烈度5弱以上的地震或发布特别警报（全国）时通知您。之后可在设置中更改。';

  @override
  String get onboardingDisclaimerTitle => '使用前的重要提示';

  @override
  String get onboardingAgreeAndStart => '同意并开始';

  @override
  String get disclaimerText =>
      '摄像头画面只反映有限范围内的状况。受摄像头性能、光照环境和气象条件影响，画面可能不清晰。是否避难请依据水位信息、气象警报以及地方政府发布的避难信息判断。本软件仅提供参考信息。';

  @override
  String get updateRequiredTitle => '需要更新';

  @override
  String updateRequiredBody(String store) {
    return '此版本已停止支持。\n请从 $store 更新到最新版本。';
  }

  @override
  String updateOpenStore(String store) {
    return '打开 $store';
  }

  @override
  String get categoryRiver => '河川';

  @override
  String get categoryRoad => '道路';

  @override
  String get categoryVolcano => '火山';

  @override
  String get categoryDam => '水坝';

  @override
  String get categoryCoast => '海岸';

  @override
  String get categoryPort => '港口';

  @override
  String get categoryScenic => '景观';

  @override
  String get categoryHealing => '治愈';

  @override
  String get categorySky => '天空';

  @override
  String get categoryOther => '其他';

  @override
  String get pref01 => '北海道';

  @override
  String get pref02 => '青森';

  @override
  String get pref03 => '岩手';

  @override
  String get pref04 => '宫城';

  @override
  String get pref05 => '秋田';

  @override
  String get pref06 => '山形';

  @override
  String get pref07 => '福岛';

  @override
  String get pref08 => '茨城';

  @override
  String get pref09 => '栃木';

  @override
  String get pref10 => '群马';

  @override
  String get pref11 => '埼玉';

  @override
  String get pref12 => '千叶';

  @override
  String get pref13 => '东京';

  @override
  String get pref14 => '神奈川';

  @override
  String get pref15 => '新泻';

  @override
  String get pref16 => '富山';

  @override
  String get pref17 => '石川';

  @override
  String get pref18 => '福井';

  @override
  String get pref19 => '山梨';

  @override
  String get pref20 => '长野';

  @override
  String get pref21 => '岐阜';

  @override
  String get pref22 => '静冈';

  @override
  String get pref23 => '爱知';

  @override
  String get pref24 => '三重';

  @override
  String get pref25 => '滋贺';

  @override
  String get pref26 => '京都';

  @override
  String get pref27 => '大阪';

  @override
  String get pref28 => '兵库';

  @override
  String get pref29 => '奈良';

  @override
  String get pref30 => '和歌山';

  @override
  String get pref31 => '鸟取';

  @override
  String get pref32 => '岛根';

  @override
  String get pref33 => '冈山';

  @override
  String get pref34 => '广岛';

  @override
  String get pref35 => '山口';

  @override
  String get pref36 => '德岛';

  @override
  String get pref37 => '香川';

  @override
  String get pref38 => '爱媛';

  @override
  String get pref39 => '高知';

  @override
  String get pref40 => '福冈';

  @override
  String get pref41 => '佐贺';

  @override
  String get pref42 => '长崎';

  @override
  String get pref43 => '熊本';

  @override
  String get pref44 => '大分';

  @override
  String get pref45 => '宫崎';

  @override
  String get pref46 => '鹿儿岛';

  @override
  String get pref47 => '冲绳';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsSupportTitle => '支持开发者';

  @override
  String get settingsSupportBody => '一罐咖啡（¥200）起。请支持个人开发的持续进行';

  @override
  String get settingsSupportButton => '支持';

  @override
  String get settingsSectionNotify => '灾害通知';

  @override
  String get settingsQuakeTitle => '烈度5弱以上的地震';

  @override
  String get settingsQuakeSubtitleOff => '发生大地震时通知您，并引导至周边的摄像头';

  @override
  String settingsQuakeSubtitleOn(String level) {
    return '通知级别：$level';
  }

  @override
  String get settingsWarningTitle => '特别警报';

  @override
  String get settingsWarningSubtitle => '发布大雨、暴风、暴潮等特别警报时通知您';

  @override
  String get settingsSnowWarningSubtitle => '所选地区发布时通知您';

  @override
  String get settingsSnowAreaWholePref => '整个都道府县';

  @override
  String get settingsSnowAreaHint => '可选择整个都道府县或市区町村。未选择任何地区时，通知范围为全国';

  @override
  String get settingsNotifyArea => '接收通知的地区';

  @override
  String get settingsNotifyAreaAll => '全国';

  @override
  String settingsNotifyAreaSummary(String first, int count) {
    return '$first 等$count个地区';
  }

  @override
  String get settingsNotifyAreaHint => '仅通知所选都道府县的警报。未选择任何地区时，通知范围为全国';

  @override
  String get settingsNotifyAreaResetAll => '恢复为全国';

  @override
  String get settingsNotifyLevel => '接收通知的级别';

  @override
  String get settingsNotifyLevelSpecialOnly => '仅特别警报（等级5）';

  @override
  String get settingsNotifyLevelDangerUp => '从危险警报起（等级4以上）';

  @override
  String get settingsNotifyLevelNote => '危险警报是相当于大雨、洪水、暴潮、土石流警戒等级4的发布';

  @override
  String get settingsNotifyDelayNote => '※通知可能比气象厅发布晚5〜15分钟左右，不能代替紧急地震速报';

  @override
  String get settingsNotifyDenied => '未获得通知权限。请在设备的“设置”应用中允许通知';

  @override
  String get settingsSectionData => '数据获取';

  @override
  String get settingsWifiOnly => '仅在 Wi-Fi 连接时获取图像';

  @override
  String get settingsWifiOnlySubtitle => '可减少移动数据流量（地图和摄像头列表仍会显示）';

  @override
  String get settingsClearCache => '删除缓存';

  @override
  String get settingsClearCacheSubtitle => '清除摄像头列表等已保存的数据并重新获取';

  @override
  String get settingsClearCacheDone => '已删除缓存并重新获取';

  @override
  String get settingsSectionFilterDefaults => '筛选的初始设置';

  @override
  String get settingsShowWorld => '显示日本以外的摄像头';

  @override
  String get settingsVideoOnly => '仅视频摄像头';

  @override
  String get settingsHideUncertain => '隐藏位置不确切的摄像头';

  @override
  String get settingsHideUncertainSubtitle => '隐藏黄色边框的图钉（大致位置／代表点）';

  @override
  String get settingsFilterDefaultsNote => '此处的设置将作为下次启动时的初始状态（也可从地图图例中临时更改）';

  @override
  String get settingsSectionRequest => '摄像头的添加与删除申请';

  @override
  String get settingsRequestForm => '咨询与申请表单';

  @override
  String get settingsRequestFormSubtitle =>
      '如需申请添加摄像头或要求删除已刊登的内容，请使用此表单（无需登录）。对于设置方、运营方提出的删除请求，我们会迅速处理';

  @override
  String get settingsSectionLicense => '出处与许可';

  @override
  String get settingsAttributionList => '出处与许可一览';

  @override
  String get settingsAttributionListSubtitle => '摄像头画面提供方的一览';

  @override
  String get settingsTerms => '使用条款';

  @override
  String get settingsPrivacy => '隐私政策';

  @override
  String get settingsLegalJapaneseOnly => '使用条款和隐私政策的正文仅有日语版（以日语为正式文本）';

  @override
  String get settingsSectionAbout => '关于本软件';

  @override
  String get settingsVersion => '版本';

  @override
  String get settingsInvite => '邀请好友';

  @override
  String settingsInviteSubtitle(String store) {
    return '通过二维码或链接分享 $store 页面';
  }

  @override
  String settingsInviteDialogBody(String store) {
    return '扫描二维码或发送链接，\n即可打开 $store 的应用页面';
  }

  @override
  String get settingsInviteShareText => 'Japan Live Camera Map - 河川、道路、防灾';

  @override
  String get settingsLinkCopied => '已复制链接';

  @override
  String get settingsReview => '为本软件评分';

  @override
  String settingsReviewSubtitle(String store) {
    return '在 $store 撰写评价';
  }

  @override
  String get settingsOtherApps => '开发者的其他软件';

  @override
  String get settingsShowMoreApps => '查看其他软件';

  @override
  String get settingsSectionDisclaimer => '免责';

  @override
  String get settingsOssLicenses => '开源许可';

  @override
  String get settingsNotifyDiag => '通知诊断';

  @override
  String get settingsNotifyDiagSubtitle => '收不到通知时确认状态';

  @override
  String get settingsNotifyDiagUnlocked => '已显示通知诊断（位于“灾害通知”项内）';

  @override
  String settingsNotifyPermission(String value) {
    return '通知权限：$value';
  }

  @override
  String settingsNotifyApns(String value) {
    return 'APNs 令牌：$value';
  }

  @override
  String get settingsNotifyFcm => 'FCM 令牌：';

  @override
  String get settingsCopyToken => '复制令牌';

  @override
  String get settingsTokenCopied => '已复制 FCM 令牌';

  @override
  String get settingsCrashDiag => '崩溃诊断数据';

  @override
  String get settingsCrashDiagSubtitle => '查看并复制强制退出的记录（MetricKit）';

  @override
  String get settingsCrashDiagNone => '尚无诊断数据';

  @override
  String get settingsCrashDiagNoneHint => '尚无诊断数据。\n崩溃后重新启动软件即会记录';

  @override
  String get settingsCopyFullText => '复制全文';

  @override
  String get settingsJsonCopied => '已复制诊断 JSON';

  @override
  String get attributionScreenTitle => '出处与许可一览';

  @override
  String get attributionOpenYoutube => '在 YouTube 上查看提供方';

  @override
  String get attributionOpenSite => '打开提供方的网站';

  @override
  String listTitle(int count) {
    return '列表（$count）';
  }

  @override
  String get listSearchHint => '按摄像头名、河川名、路线名搜索';

  @override
  String get listEmpty => '没有符合条件的摄像头';

  @override
  String get listRanking => '排行榜';

  @override
  String get viewHistoryTitle => '浏览记录';

  @override
  String get viewHistoryEmpty => '暂无浏览记录。\n打开摄像头后会记录在这里。';

  @override
  String get viewHistoryNote => '仅保存在本设备上。按最新顺序最多保留500台。';

  @override
  String get viewHistoryClearConfirm => '要删除全部浏览记录吗？';

  @override
  String favoritesTitle(int count) {
    return '收藏（$count）';
  }

  @override
  String get favoritesEmpty => '尚无收藏。\n在地图上打开摄像头并点击★即可添加。';

  @override
  String get favoritesEmptyFiltered => '没有符合筛选条件的收藏';

  @override
  String get favoritesSort => '排序';

  @override
  String get favoritesSortNewest => '按添加时间从新到旧';

  @override
  String get favoritesSortOldest => '按添加时间从旧到新';

  @override
  String get favoritesSortName => '按名称';

  @override
  String get favoritesSortCategory => '按类别';

  @override
  String get favoritesToggleView => '切换显示';

  @override
  String get favoritesRefreshAll => '批量更新（每次3台依次获取）';

  @override
  String get favoritesVideoOnly => '仅视频';

  @override
  String get favoritesSortCustom => '自定义顺序';

  @override
  String get favoritesReorder => '调整顺序（拖动）';

  @override
  String get favoritesReorderTitle => '调整收藏顺序';

  @override
  String get favoritesReorderDone => '完成';

  @override
  String get favoritesReorderHint => '按住右侧的把手上下拖动。主屏幕小组件也按此顺序显示。';

  @override
  String get rankingTitle => '全国排行榜';

  @override
  String get rankingModeNow => '正在观看（24小时 TOP10）';

  @override
  String get rankingModeWeek => '观看较多（7天 TOP30）';

  @override
  String get rankingModeFavorites => '收藏最多（TOP20）';

  @override
  String get rankingNote => '基于全体用户的匿名统计生成的排行榜（每天更新）';

  @override
  String get rankingEmpty => '尚无统计数据（每天更新一次）';

  @override
  String get rankingPreparing => '全国排行榜正在准备中。\n统计每3小时进行一次。';

  @override
  String get rankingFetchFailed => '获取失败';

  @override
  String rankingFetchFailedHttp(int code) {
    return '获取失败（HTTP $code）';
  }

  @override
  String get rankingUnitViews => '次';

  @override
  String get rankingUnitFavorites => '个';

  @override
  String get detailLive => '直播中';

  @override
  String get detailLiveOffline => '当前未直播';

  @override
  String get detailLiveOfflineHint => '该频道目前没有直播（如营业时间外）。开始直播后会自动显示。';

  @override
  String get detailTimeUnknown => '获取时间不明';

  @override
  String detailRefreshEvery(int sec) {
    return '每$sec秒更新';
  }

  @override
  String detailRefreshIn(int sec) {
    return '$sec秒';
  }

  @override
  String get detailRefreshNow => '更新';

  @override
  String get detailPosRepresentative => '位置为广域代表点';

  @override
  String get detailPosApprox => '位置为大致位置';

  @override
  String get detailNotUpdating => '图像未更新';

  @override
  String get detailWorld => '日本境外';

  @override
  String get detailCategoryAndPlace => '类别与位置';

  @override
  String get detailOpenMap => '在地图上查看';

  @override
  String get detailHotelsTitle => '查找附近住宿';

  @override
  String get detailOpenSourceSite => '查看出处网站';

  @override
  String get detailOpenYoutube => '在 YouTube 上观看';

  @override
  String get detailOpenChannel => '查看频道页面';

  @override
  String get detailOpenOriginalPage => '在原页面查看';

  @override
  String get detailWatchVideo => '观看视频';

  @override
  String get detailReportProblem => '报告此摄像头的问题';

  @override
  String get detailNearby => '周边的摄像头';

  @override
  String detailDistanceKm(String km) {
    return '约${km}km';
  }

  @override
  String get detailWifiOnlyBlocked => '根据设置，仅在 Wi-Fi 连接时获取图像';

  @override
  String get detailNoImage => '当前无法获取画面';

  @override
  String get detailEmbedBlockedYoutube => '由于提供方的设置，\n此画面无法在软件内播放';

  @override
  String get detailEmbedBlockedPage => '根据发布方的使用条件，\n无法在软件内显示';

  @override
  String get detailIHighwayTitle => '在 NEXCO 官方“iHighway”\n查看实时摄像头';

  @override
  String get detailIHighwayBody => '点击后将在软件内浏览器中打开官方网站，\n并自动移动到此摄像头的位置';

  @override
  String get detailIHighwayHost => 'ihighway.jp（NEXCO 官方）';

  @override
  String get detailMapTileGsi => '地理院瓦片';

  @override
  String get elevationLoading => '海拔 …';

  @override
  String elevationValue(String value, String source) {
    return '海拔 $value（$source）';
  }

  @override
  String timeTakenAt(String time, String relative) {
    return '$time 获取$relative';
  }

  @override
  String get timeRelJustNow => '（刚刚）';

  @override
  String timeRelMinutes(int n) {
    return '（$n分钟前）';
  }

  @override
  String timeRelHours(int n) {
    return '（$n小时前）';
  }

  @override
  String timeMonthDay(int month, int day) {
    return '$month月$day日';
  }

  @override
  String get intensity5Lower => '近5级';

  @override
  String get intensity5Upper => '超5级';

  @override
  String get intensity6Lower => '近6级';

  @override
  String get intensity6Upper => '超6级';

  @override
  String get quakeLevel5Lower => '烈度5弱以上';

  @override
  String get quakeLevel5Upper => '烈度5强以上';

  @override
  String get quakeLevel6Lower => '烈度6弱以上';

  @override
  String get warning02 => '暴风雪警报';

  @override
  String get warning03 => '大雨警报';

  @override
  String get warning04 => '洪水警报';

  @override
  String get warning05 => '暴风警报';

  @override
  String get warning06 => '大雪警报';

  @override
  String get warning07 => '海浪警报';

  @override
  String get warning08 => '暴潮警报';

  @override
  String get warning09 => '土石流警报';

  @override
  String get warning43 => '大雨危险警报';

  @override
  String get warning44 => '洪水危险警报';

  @override
  String get warning48 => '暴潮危险警报';

  @override
  String get warning49 => '土石流危险警报';

  @override
  String get warning32 => '暴风雪特别警报';

  @override
  String get warning33 => '大雨特别警报';

  @override
  String get warning34 => '洪水特别警报';

  @override
  String get warning35 => '暴风特别警报';

  @override
  String get warning36 => '大雪特别警报';

  @override
  String get warning37 => '海浪特别警报';

  @override
  String get warning38 => '暴潮特别警报';

  @override
  String get warning39 => '土石流特别警报';

  @override
  String get advisory10 => '大雨注意报';

  @override
  String get advisory12 => '大雪注意报';

  @override
  String get advisory13 => '风雪注意报';

  @override
  String get advisory14 => '闪电注意报';

  @override
  String get advisory15 => '强风注意报';

  @override
  String get advisory16 => '波浪注意报';

  @override
  String get advisory17 => '化雪注意报';

  @override
  String get advisory18 => '洪水注意报';

  @override
  String get advisory19 => '暴潮注意报';

  @override
  String get advisory20 => '浓雾注意报';

  @override
  String get advisory21 => '干燥注意报';

  @override
  String get advisory22 => '雪崩注意报';

  @override
  String get advisory23 => '低温注意报';

  @override
  String get advisory24 => '结霜注意报';

  @override
  String get advisory25 => '结冰注意报';

  @override
  String get advisory26 => '积雪注意报';

  @override
  String get advisory29 => '土石流注意报';

  @override
  String get mapLocationDenied => '未获得位置信息使用权限（可在“设置”中更改）';

  @override
  String get mapLocationFailed => '无法获取当前位置';

  @override
  String get mapLegendTitle => '摄像头筛选';

  @override
  String get mapLegendSearchHint => '按摄像头名、运营方、河川／路线名搜索';

  @override
  String get mapFilterFavoritesOnly => '仅收藏';

  @override
  String get mapFilterOkOnly => '仅当前有画面的';

  @override
  String get mapFilterIntro => '更改会立即生效。图层不会改变。';

  @override
  String get mapFilterBackToMap => '返回地图';

  @override
  String get mapLegendLiveDot => '红点 = 视频（直播）';

  @override
  String get mapLegendUncertain => '黄色边框 = 位置未确定（大致／代表点）';

  @override
  String get mapLegendFrozen => '半透明 = 图像长时间未更新';

  @override
  String get mapLegendFavorite => '金色星标 = 已收藏';

  @override
  String get mapLegendCluster => '数字圆圈 = 周边摄像头的聚合（点击可放大）';

  @override
  String get mapSearchTitle => '搜索地名・摄像头';

  @override
  String get mapSearchHint => '地名・地址・摄像头名称（例：涩谷、隅田川）';

  @override
  String get mapSearchNotFound => '未找到。请尝试用地名、地址或摄像头名搜索';

  @override
  String get mapSearchSectionCameras => '摄像头';

  @override
  String get mapSearchSectionPlaces => '地点';

  @override
  String get placeSearchBack => '返回';

  @override
  String get placeSearchClear => '清除';

  @override
  String get placeSearchFillTooltip => '将该建议填入搜索框';

  @override
  String get placeSearchClearAll => '全部删除';

  @override
  String get placeSearchClearAllConfirm => '要删除全部搜索记录吗？';

  @override
  String get placeSearchRemoveOne => '从记录中删除';

  @override
  String get placeSearchRecentTitle => '最近搜索';

  @override
  String mapPointCameras(int count) {
    return '此地点的摄像头（$count台）';
  }

  @override
  String mapFilteredCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '筛选中 $countString台';
  }

  @override
  String mapTotalCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString台';
  }

  @override
  String get mapCountLoading => '加载中…';

  @override
  String get mapCountNoMatch => '没有符合条件的摄像头';

  @override
  String get mapClearFilters => '清除';

  @override
  String get mapLayersTooltip => '地图图层';

  @override
  String get mapPanelSearchHint => '按地名・摄像头名称搜索';

  @override
  String get mapPanelRoute => '路线';

  @override
  String get mapPanelLayers => '图层';

  @override
  String get mapPanelLayersOn => '图层 已开启';

  @override
  String get mapPanelFilter => '筛选';

  @override
  String mapPanelFilterCount(int count) {
    return '筛选 $count';
  }

  @override
  String get mapPanelMore => '更多';

  @override
  String get mapPanelMoreTitle => '地图操作';

  @override
  String get mapPanelMoreSubtitle => '前往常去的地点和即将经过的道路';

  @override
  String get mapZoomIn => '放大';

  @override
  String get mapZoomOut => '缩小';

  @override
  String get mapMyLocation => '当前位置';

  @override
  String get mapSheetTitle => '图层和筛选';

  @override
  String mapSheetLayerPrefix(String name) {
    return '图层: $name';
  }

  @override
  String get bosaiTitle => '灾害速报';

  @override
  String get bosaiTabQuake => '地震・海啸';

  @override
  String get bosaiTabWarning => '气象警报';

  @override
  String get bosaiTabHeat => '中暑';

  @override
  String get bosaiWarnHereTitle => '当前位置的警报和注意报';

  @override
  String get bosaiWarnHereNone => '没有正在发布的警报和注意报';

  @override
  String get bosaiWarnHereUnavailable => '无法获取当前位置的警报和注意报';

  @override
  String get bosaiNoWarnings => '当前没有正在发布的警报和注意报';

  @override
  String get bosaiWarningNoteNone => '来源：气象厅。当前没有发布警报和特别警报。仅有注意报的地区可在上方一览中确认。';

  @override
  String get bosaiWarningNote => '来源：气象厅 气象警报・注意报。点击后将显示该都道府县的摄像头列表。';

  @override
  String bosaiAdvisoryRegions(int count) {
    return '正在发布注意报的地区（$count个都道府县）';
  }

  @override
  String bosaiWarningAreasTitle(String pref) {
    return '$pref的警报发布地区';
  }

  @override
  String bosaiAdvisoryAreasTitle(String pref) {
    return '$pref的注意报发布地区';
  }

  @override
  String get bosaiMuniNote => '来源：气象厅。点击后将显示该市区町村的摄像头列表';

  @override
  String get bosaiMuniFetchFailed => '无法获取发布区域的详细信息';

  @override
  String get bosaiMuniNone => '当前没有正在发布的市区町村';

  @override
  String bosaiCameraCount(int count) {
    return '摄像头$count台';
  }

  @override
  String get bosaiNoCamera => '无摄像头';

  @override
  String bosaiMuniCamerasTitle(String name) {
    return '$name的摄像头（警报发布中）';
  }

  @override
  String get settingsJmaDictionary => '关于防灾用语的翻译';

  @override
  String get settingsJmaDictionaryNote =>
      '警报名称、注意报名称、烈度等各语言译文依据气象厅《气象信息等多语言辞典》。来源：气象厅官网';

  @override
  String get hazardFloodTitle => '洪水淹水预想区域（假定最大规模）';

  @override
  String get hazardLandslideTitle => '土砂灾害警戒区域（崖崩·泥石流·滑坡）';

  @override
  String get hazardTsunamiTitle => '海啸淹水预想';

  @override
  String get hazardHightideTitle => '暴潮淹水预想区域';

  @override
  String get hazardLandslideSteepSlope => '陡坡地';

  @override
  String get hazardLandslideDebrisFlow => '土石流';

  @override
  String get hazardLandslideSlide => '滑坡';

  @override
  String get hazardDisclaimer => '最新且详细的信息请查阅各市町村的灾害风险地图。是否避难请遵从地方政府发布的避难信息';

  @override
  String get facilityKindWater => '供水点与应急供水设施';

  @override
  String get facilityKindStock => '防灾储备仓库';

  @override
  String get facilityKindFireWater => '消防水源（消火栓、消防水池）';

  @override
  String get facilityKindWaterShort => '供水点';

  @override
  String get facilityKindStockShort => '储备仓库';

  @override
  String get facilityKindFireWaterShort => '消防水源';

  @override
  String get facilityDisclaimer => '仅限已公开数据的地方政府。最新信息请向各地方政府确认';

  @override
  String get facilityNoData => '此地区尚无数据';

  @override
  String get shelterHazardFlood => '洪水';

  @override
  String get shelterHazardSediment => '土石流';

  @override
  String get shelterHazardHightide => '暴潮';

  @override
  String get shelterHazardEarthquake => '地震';

  @override
  String get shelterHazardTsunami => '海啸';

  @override
  String get shelterHazardFire => '火灾';

  @override
  String get shelterHazardInlandFlood => '内涝';

  @override
  String get shelterHazardVolcano => '火山';

  @override
  String get shelterDisclaimer => '最新且详细的情况请向各市町村确认';

  @override
  String get riskLandTitle => '土石流危险分布图（Kikikuru）';

  @override
  String get riskInundTitle => '水灾危险分布图（Kikikuru）';

  @override
  String get riskFloodTitle => '洪水危险分布图（Kikikuru）';

  @override
  String get riskLandSubtitle => '土石流灾害的危险度（1km网格、每10分钟更新）';

  @override
  String get riskInundSubtitle => '水灾的危险度（1km网格、每10分钟更新）';

  @override
  String get riskFloodSubtitle => '洪水灾害的危险度（按河川、每10分钟更新）';

  @override
  String get riskLevelWatch => '留意后续信息';

  @override
  String get riskLevelCaution => '注意';

  @override
  String get riskLevelWarning => '警戒';

  @override
  String get riskLevelDanger => '危险';

  @override
  String get riskLevelCritical => '灾害逼近';

  @override
  String get wbgtLevelDanger => '危险';

  @override
  String get wbgtLevelSevereWarning => '严重警戒';

  @override
  String get wbgtLevelWarning => '警戒';

  @override
  String get wbgtLevelCaution => '注意';

  @override
  String get wbgtLevelSafe => '基本安全';

  @override
  String get heatAlertSpecial => '中暑特别警报';

  @override
  String get heatAlertSpecialPending => '中暑特别警报（判定中）';

  @override
  String get heatAlertWarning => '中暑警报';

  @override
  String get heatAlertDisclaimer => '本信息仅供参考。正式发布请查阅中暑预防信息网站等';

  @override
  String get languageNameZhHans => '简体中文';

  @override
  String get languageNameZhHant => '繁體中文';

  @override
  String get languageNameKo => '한국어（韩语）';

  @override
  String get languageNameVi => 'Tiếng Việt（越南语）';

  @override
  String get mapLayerPanelSubtitle => '地图上一次只能叠加一种图层。';

  @override
  String get mapControllerExpand => '展开';

  @override
  String get mapControllerCollapse => '收起';

  @override
  String get mapLayerNone => '不显示';

  @override
  String get mapLayerSectionWeather => '气象';

  @override
  String get mapLayerRainRadarTitle => '雨云雷达（当前）';

  @override
  String get mapLayerRainRadarSubtitle => '高清降水实时预测、每5分钟更新';

  @override
  String get mapLayerQuakesTitle => '震源';

  @override
  String get mapQuakePeriodLabel => '震源时段';

  @override
  String get mapQuakePeriodDay => '24小时';

  @override
  String get mapQuakePeriodWeek => '7天';

  @override
  String get mapQuakePeriodMonth => '30天';

  @override
  String get mapLayerRain24hTitle => '24小时降雨量';

  @override
  String get mapLayerRain24hSubtitle => '气象厅的解析雨量（面）＋放大后显示 AMeDAS 观测值';

  @override
  String get mapLayerSectionHazard => '灾害风险地图';

  @override
  String get mapLayerSectionOther => '其他';

  @override
  String get mapHazardLandslideSubtitle => '陡坡地、土石流、滑坡（黄=警戒区域／红=特别警戒区域）';

  @override
  String get mapHazardDepthSubtitle => '用颜色区分显示预想的淹水深度';

  @override
  String get mapShelterTitle => '避难场所';

  @override
  String get mapLayerShelterTitle => '避难场所（指定紧急避难场所、指定避难所）';

  @override
  String get mapLayerShelterSubtitle => '放大后显示。可按灾害种类筛选';

  @override
  String get mapFacilityTitle => '防灾据点';

  @override
  String get mapLayerFacilityTitle => '防灾据点（供水点、防灾储备仓库）';

  @override
  String get mapLayerFacilitySubtitle => '放大后显示。可按种类筛选';

  @override
  String mapQuakeNearbyTitle(int count) {
    return '此附近的地震 $count次';
  }

  @override
  String get mapQuakeUnknownPlace => '震源（详情未发布）';

  @override
  String mapQuakeMaxIntensity(String value) {
    return '最大烈度$value';
  }

  @override
  String mapNearbyCamerasTitle(String name) {
    return '$name 周边的摄像头';
  }

  @override
  String get mapQuakeTapHint => '点击可在地图上显示各地震度。点击摄像头图标可查看周边（50km以内）的实时摄像头。';

  @override
  String get mapQuakeShowIntensity => '在地图上显示各地震度';

  @override
  String get mapQuakeNearbyCameras => '周边实时摄像头（50km以内）';

  @override
  String mapQuakeDepth(int km) {
    return '深度约${km}km';
  }

  @override
  String get mapQuakeDepthShallow => '极浅';

  @override
  String get mapQuakeBack => '返回震源列表';

  @override
  String mapQuakeIntensityLegend(String place) {
    return '$place 各地震度';
  }

  @override
  String get mapQuakeIntensityNone => '此次地震的各地震度尚未发布。';

  @override
  String get mapQuakeIntensityLoading => '正在获取各地震度…';

  @override
  String get mapQuakeIntensityNote => '缩小时按地区显示，放大后按市区町村和观测点显示震度。';

  @override
  String get bosaiQuakeShowMap => '在地图上查看各地震度';

  @override
  String get mapShelterNoticeTitle => '关于避难场所图层';

  @override
  String get mapShelterNoticeBody =>
      '・“指定紧急避难场所”是为躲避灾害危险、保护生命而逃往的场所，“指定避难所”是可停留一段时间的设施（以双层边框显示）\n・指定紧急避难场所按灾害种类分别指定，根据灾害种类不同，有些场所可能无法用于避难\n・信息由市町村提供，可能不是最新的，也可能有未收录的场所。准确信息请向相关市町村确认';

  @override
  String get mapShelterHazardAll => '全部';

  @override
  String get mapShelterDesignated => '指定避难所';

  @override
  String get mapShelterHazardsLabel => '对应的灾害种类';

  @override
  String get mapOpenRoute => '在 Google 地图中查看路线';

  @override
  String get mapNearbyCamerasButton => '周边的实时摄像头';

  @override
  String get mapFacilityNoticeTitle => '关于防灾据点图层';

  @override
  String get mapFacilityNoticeBody =>
      '・汇总了各地方政府作为开放数据公开的“应急供水设施”“储备仓库”“消防水源设施”一览。仅包含已公开数据的地方政府，未覆盖全国\n・消火栓和消防水池是消防作业用的设备，并非供一般民众使用\n・供水点在灾害发生时才开设，平时不一定能取水\n・更新时间因地方政府而异。准确信息请向各地方政府确认';

  @override
  String mapFacilityOwner(String owner) {
    return '提供：$owner';
  }

  @override
  String get mapFacilityGeocodedNote => '此位置根据地址推算得出（可能与实际位置有偏差）';

  @override
  String get mapFacilitySourceDataset => '出处（数据集）';

  @override
  String mapNowcastSpanHours(String value) {
    return '$value小时';
  }

  @override
  String mapNowcastSpanMinutes(int value) {
    return '$value分钟';
  }

  @override
  String get mapNowcastNow => '当前（实测）';

  @override
  String get mapNowcastForecastHourly => '预报、1小时雨量';

  @override
  String get mapNowcastForecast => '预测';

  @override
  String mapNowcastAfter(String span, String kind) {
    return '$span后（$kind）';
  }

  @override
  String mapNowcastBefore(String span) {
    return '$span前（实测）';
  }

  @override
  String get mapNowcastBackToNow => '回到当前';

  @override
  String get mapNowcastNowMarker => '▲ 当前';

  @override
  String mapNowcastLast(String label) {
    return '$label（6小时后）';
  }

  @override
  String mapLegendRainRadar(String label) {
    return '雨云雷达 $label';
  }

  @override
  String mapLegendRainRadarKind(String label, String kind) {
    return '雨云雷达 $label（$kind）';
  }

  @override
  String get mapLegendRainWeak => '弱';

  @override
  String mapLegendQuakes(String period, int count) {
    return '震源 $period（$count次）';
  }

  @override
  String mapLegendIntensity(String value) {
    return '烈度$value';
  }

  @override
  String get mapLegendIntensity6Up => '近6级〜';

  @override
  String mapLegendRain24h(String label) {
    return '24小时降雨量 $label';
  }

  @override
  String mapLegendRain24hZoom(String label) {
    return '24小时降雨量 $label（放大显示观测值）';
  }

  @override
  String mapLegendLandslide(String title) {
    return '$title（警戒／特别警戒）';
  }

  @override
  String get mapLegendShelterZoomIn => '避难场所（放大后显示避难场所）';

  @override
  String mapLegendShelter(int count) {
    return '避难场所（$count处）';
  }

  @override
  String mapLegendShelterCluster(int count) {
    return '避难场所（$count处、聚合显示）';
  }

  @override
  String mapLegendShelterHazard(String hazard, int count) {
    return '避难场所・$hazard（$count处）';
  }

  @override
  String mapLegendShelterHazardCluster(String hazard, int count) {
    return '避难场所・$hazard（$count处、聚合显示）';
  }

  @override
  String get mapLegendShelterEmergency => '指定紧急避难场所';

  @override
  String get mapLegendShelterDesignated => '双层边框=指定避难所';

  @override
  String get mapLegendFacilityZoomIn => '防灾据点（放大后显示防灾据点）';

  @override
  String mapLegendFacilityNoData(String message) {
    return '防灾据点（$message）';
  }

  @override
  String mapLegendFacility(int count) {
    return '防灾据点（$count处）';
  }

  @override
  String mapLegendFacilityCluster(int count) {
    return '防灾据点（$count处、聚合显示）';
  }

  @override
  String get mapLegendFetchFailed => '无法获取';

  @override
  String get mapShelterFetchFailed => '无法获取避难场所（点击重试）';

  @override
  String get mapFacilityFetchFailed => '无法获取防灾据点（点击重试）';

  @override
  String mapRainTooltip(String name, String mm) {
    return '$name 24小时 ${mm}mm';
  }

  @override
  String get bosaiFetchFailedPull => '获取失败（下拉可重试）';

  @override
  String get bosaiTsunamiInfo => '海啸信息';

  @override
  String get bosaiUnknownPlace => '不明';

  @override
  String bosaiFetchFailedDetail(String error) {
    return '获取失败（$error）';
  }

  @override
  String get bosaiTimeJustNow => '刚刚';

  @override
  String bosaiTimeMinutesAgo(int n) {
    return '$n分钟前';
  }

  @override
  String bosaiTimeHoursAgo(int n) {
    return '$n小时前';
  }

  @override
  String bosaiTimeMonthDayHour(int month, int day, int hour) {
    return '$month月$day日 $hour点左右';
  }

  @override
  String bosaiQuakeIntensityTitle(String place) {
    return '$place的烈度';
  }

  @override
  String bosaiNearbyCamerasTitle(String place) {
    return '$place周边的摄像头';
  }

  @override
  String get bosaiQuakeEmpty => '最近72小时内没有地震信息';

  @override
  String bosaiQuakeAsOf(String time) {
    return '（截至$time、从新到旧）';
  }

  @override
  String bosaiQuakeNote(String at) {
    return '来源：气象厅 地震信息（最近72小时）$at。点击后将显示发生震动的市区町村的实时摄像头列表（若没有按市区町村的烈度信息，则显示震源周边的摄像头）。';
  }

  @override
  String get bosaiBadgeTsunami => '海啸';

  @override
  String bosaiBadgeIntensity(String value) {
    return '烈度\n$value';
  }

  @override
  String bosaiMuniObserved(int count) {
    return '在$count个市区町村观测到';
  }

  @override
  String bosaiWarningStaleAt(String time) {
    return '无法获取最新信息（正在显示截至$time的信息）';
  }

  @override
  String bosaiWarningAsOf(String time) {
    return '截至$time';
  }

  @override
  String get bosaiHeatOffSeason => '当前不在中暑警报的运行期间（每年4月下旬至10月下旬发布）';

  @override
  String bosaiHeatReportAt(int month, int day, String hour) {
    return '（$month/$day $hour点发布）';
  }

  @override
  String get bosaiHeatTapHint => '点击后将显示该都道府县的摄像头列表。';

  @override
  String get bosaiHeatNone => '当前没有发布中暑警报';

  @override
  String get bosaiHeatToday => '今天';

  @override
  String get bosaiHeatTomorrow => '明天';

  @override
  String bosaiHeatPrefCamerasTitle(String pref) {
    return '$pref的摄像头（中暑警报）';
  }

  @override
  String get bosaiWbgtCardTitle => '附近地点的暑热指数（WBGT）';

  @override
  String get bosaiWbgtUnavailable => '无法获取';

  @override
  String bosaiApproxDistance(String value) {
    return '约$value';
  }

  @override
  String get bosaiWbgtNow => '当前';

  @override
  String get bosaiWbgtNoCurrent => '无实测值';

  @override
  String bosaiWbgtLevelAt(String level, String time) {
    return '$level（$time）';
  }

  @override
  String get bosaiWbgtForecast => '预测';

  @override
  String bosaiWbgtHour(int hour) {
    return '$hour点';
  }

  @override
  String bosaiWbgtNextDayHour(int hour) {
    return '次日$hour点';
  }

  @override
  String bosaiWbgtDateHour(int month, int day, int hour) {
    return '$month/$day $hour点';
  }

  @override
  String get bosaiQuakeMuniNote =>
      '来源：气象厅 地震信息（按烈度从大到小）。点击后将显示该市区町村的摄像头列表。没有摄像头的市区町村将显示震源周边的摄像头。';

  @override
  String get bosaiEpicenterNearby => '震源周边的摄像头（按距离排序）';

  @override
  String bosaiMuniCodeFallback(String code) {
    return '市区町村 $code';
  }

  @override
  String bosaiPrefEpicenterFallback(String pref) {
    return '$pref・显示震源周边的摄像头';
  }

  @override
  String bosaiMuniIntensityCamerasTitle(String name, String intensity) {
    return '$name的摄像头（烈度$intensity）';
  }

  @override
  String bosaiLiveOnly(int count) {
    return '仅LIVE（$count）';
  }

  @override
  String get bosaiMuniFallbackNote => '由于没有对应此市区町村的摄像头，正在显示该都道府县内的全部摄像头';

  @override
  String get bosaiPrefNoCameras => '此都道府县没有摄像头';

  @override
  String get bosaiNoLiveCameras => '没有 LIVE 直播的摄像头';

  @override
  String get bosaiNoCamerasWithin50km => '50km以内没有摄像头';

  @override
  String get tipTitle => '支持开发者';

  @override
  String get tipIntro =>
      '本软件由个人开发和运营。您的支持将用于摄像头的调查与添加、监控服务器的维护、气象数据的支持等，也是持续更新的动力。支持完全自愿。功能没有差别，只是作为答谢，在一段时间内不显示广告。';

  @override
  String get tipCoffeeTitle => '用一罐咖啡歇口气';

  @override
  String get tipCoffeeSubtitle => '请开发者喝一罐开发间隙的咖啡';

  @override
  String get tipSweetsTitle => '用甜点补充糖分';

  @override
  String get tipSweetsSubtitle => '支持专注编码时的甜点与咖啡费用';

  @override
  String get tipLunchTitle => '用午餐为开发加油';

  @override
  String get tipLunchSubtitle => '请开发者吃一顿营养丰富的午餐，为下一个新功能做准备';

  @override
  String get tipDevToolsTitle => '支持开发工具费用';

  @override
  String get tipDevToolsSubtitle => '支持摄像头调查和服务器监控所用服务的费用';

  @override
  String get tipPreparing => '支持选项正在准备中。请稍后再试。';

  @override
  String get tipUnavailable => '此设备无法使用应用内购买。';

  @override
  String get tipPurchaseStartFailed => '无法开始购买';

  @override
  String get tipThanks => '感谢您的支持！这将成为开发的动力。';

  @override
  String tipPurchaseFailed(String error) {
    return '无法完成购买（$error）';
  }

  @override
  String get tipAdFreeTitle => '对您支持的答谢';

  @override
  String get tipAdFreeIntro =>
      '您的支持是对开发者的鼓励，并非购买去广告功能。作为小小的答谢，在您支持之后的一段时间内，应用不会显示广告。';

  @override
  String tipAdFreeTier(int months, String perMonth) {
    return '答谢：$months个月不显示广告（每月$perMonth）';
  }

  @override
  String tipAdFreeActive(String date) {
    return '答谢的无广告期间：至$date';
  }

  @override
  String tipAdFreeThanks(String date) {
    return '感谢您的支持！作为答谢，到$date为止不会显示广告。';
  }

  @override
  String get tipAdFreeNote => '答谢期间仅保存在本设备中，重新安装或更换手机时不会继承。期间内再次支持时，会累加到剩余期间。';

  @override
  String settingsSupportAdFree(String date) {
    return '答谢的无广告期间：至$date';
  }

  @override
  String get tipUnknownError => '未知错误';

  @override
  String get tipNoticeTitle => '购买前请确认';

  @override
  String tipNoticeBody(String store, String vendor) {
    return '支持将通过 $store 的应用内购买处理（退款遵循 $vendor 的规定）。';
  }

  @override
  String get tipEula => 'EULA（Apple 标准使用许可协议）';

  @override
  String settingsDiagCrashRecords(int count, String name) {
    return '记录：$count条\n最新：$name';
  }

  @override
  String get settingsDiagKindCrash => '崩溃';

  @override
  String get settingsDiagKindHang => '无响应';

  @override
  String get settingsDiagKindCpu => 'CPU 异常';

  @override
  String get settingsDiagKindDiskWrite => '磁盘写入异常';

  @override
  String settingsDiagCrashKinds(String kinds) {
    return '类型：$kinds';
  }

  @override
  String settingsDiagReadError(String error) {
    return '读取错误：$error';
  }

  @override
  String get settingsDiagFetchFailed => '获取失败';

  @override
  String get settingsDiagNotAcquired => '未获取(null)';

  @override
  String settingsDiagAcquired(String prefix) {
    return '已获取($prefix…)';
  }

  @override
  String settingsDiagError(String error) {
    return '错误：$error';
  }

  @override
  String get stockpileTitle => '防灾储备';

  @override
  String get stockpileEntryTitle => '防灾储备（物资清单）';

  @override
  String get stockpileEntrySubtitle => '根据家庭人数计算所需数量并逐项确认';

  @override
  String get stockpileBosaiLink => '储备够了吗？打开物资清单';

  @override
  String get stockpileHouseholdTitle => '家庭人数';

  @override
  String get stockpileAdults => '成人';

  @override
  String get stockpileChildren => '儿童';

  @override
  String get stockpileDaysLabel => '储备天数';

  @override
  String stockpileDaysValue(int days) {
    return '$days天份';
  }

  @override
  String get stockpileSummaryTitle => '所需数量参考';

  @override
  String stockpileSummaryWater(int liters) {
    return '水 ${liters}L';
  }

  @override
  String stockpileSummaryMeals(int meals) {
    return '食物 $meals餐';
  }

  @override
  String get stockpileSummaryNote => '基于日本内阁府、农林水产省的参考标准（每人每天3L水、3餐）计算';

  @override
  String get stockpileSourceMaff => '农林水产省“家庭储备门户”';

  @override
  String get stockpileSourceCao => '内阁府“防灾信息页面”';

  @override
  String stockpileProgress(int done, int total) {
    return '已完成 $done/$total';
  }

  @override
  String stockpileRequired(String quantity, String unit) {
    return '需要 $quantity$unit';
  }

  @override
  String get stockpileSearchButton => '查找';

  @override
  String get stockpileExpirySet => '登记保质期';

  @override
  String stockpileExpiryOn(String date) {
    return '保质期 $date';
  }

  @override
  String get stockpileExpirySoon => '即将到期';

  @override
  String get stockpileExpired => '已过期';

  @override
  String get stockpileExpiryClear => '清除保质期';

  @override
  String get stockpileAddItem => '添加项目';

  @override
  String get stockpileItemNameLabel => '物品名称';

  @override
  String get stockpileItemQuantityLabel => '需要数量';

  @override
  String get stockpileItemCategoryLabel => '分类';

  @override
  String get stockpileDeleteItem => '删除项目';

  @override
  String get stockpileMarkPrepared => '已备好';

  @override
  String get stockpileSectionExpiry => '保质期';

  @override
  String get stockpileItemTapHint => '点击项目可登记保质期、查看选购要点和购买链接';

  @override
  String get stockpileOfficialSite => '官方网站';

  @override
  String get stockpileInfants => '婴幼儿（奶粉、尿布）';

  @override
  String stockpileNotifyExpiryBodyMany(String names, String date) {
    return '$names 即将到期（$date）';
  }

  @override
  String stockpileNotifyMoreItems(int count) {
    return '等$count项';
  }

  @override
  String get stockpileNotifyNameSeparator => '、';

  @override
  String stockpileDeleted(String item) {
    return '已删除“$item”';
  }

  @override
  String get stockpileUndo => '撤销';

  @override
  String get stockpileReset => '恢复初始状态';

  @override
  String get stockpileResetConfirm => '将清除所有勾选、保质期和添加的项目，恢复初始状态。确定吗？';

  @override
  String get stockpileSectionReminder => '提醒';

  @override
  String get stockpileExpiryReminder => '保质期前1个月提醒';

  @override
  String get stockpileExpiryReminderSubtitle => '在所登记保质期前1个月的上午9点，本机会发出通知';

  @override
  String get stockpileInspectionReminder => '检查日提醒';

  @override
  String get stockpileInspectionReminderSubtitle => '3月11日和9月1日（防灾日）上午9点通知';

  @override
  String get stockpileNotifyDenied => '未允许通知。请在系统“设置”中允许通知';

  @override
  String get stockpileNotifyTitle => '防灾储备检查';

  @override
  String stockpileNotifyExpiryBody(String item, String date) {
    return '“$item”即将到期（$date）';
  }

  @override
  String get stockpileNotifyInspectionBody => '请检查储备物资的保质期和数量';

  @override
  String get stockpileGuideWhy => '选购要点';

  @override
  String get stockpileGuideProducts => '可参考的产品';

  @override
  String get stockpileGuideProductsNote =>
      '点击可在合作商店搜索该商品（行尾的 ↗ 为厂商官方页面）。库存与价格请在各商店确认。';

  @override
  String get stockpileGuideSearch => '查找商品';

  @override
  String stockpileGuideSearchAt(String shop) {
    return '在$shop查找';
  }

  @override
  String get stockpileGuideSources => '出处';

  @override
  String get stockpileDisclaimer => '所需数量为参考值，请根据家庭情况调整';

  @override
  String get stockpileCatWaterFood => '水与食物';

  @override
  String get stockpileCatLightPower => '照明与电源';

  @override
  String get stockpileCatSanitation => '卫生';

  @override
  String get stockpileCatFirstAid => '急救与卫生用品';

  @override
  String get stockpileCatEvacuation => '避难用品';

  @override
  String get stockpileCatValuables => '贵重物品与信息';

  @override
  String get stockpileUnitLiter => 'L';

  @override
  String get stockpileUnitMeal => '餐';

  @override
  String get stockpileUnitPiece => '个';

  @override
  String get stockpileUnitSheet => '张';

  @override
  String get stockpileUnitRoll => '卷';

  @override
  String get stockpileUnitPair => '双';

  @override
  String get stockpileUnitPack => '包';

  @override
  String get stockpileUnitTimes => '次份';

  @override
  String get stockpileUnitDays => '天份';

  @override
  String get stockpileUnitSet => '套';

  @override
  String get stockpileItemWater => '长期保存水';

  @override
  String get stockpileItemStapleFood => '主食类应急食品';

  @override
  String get stockpileItemRetortFood => '软罐头食品';

  @override
  String get stockpileItemCannedFood => '罐头';

  @override
  String get stockpileItemBabyFormula => '婴儿奶粉、液态奶';

  @override
  String get stockpileItemFlashlight => '手电筒';

  @override
  String get stockpileItemBatteries => '干电池';

  @override
  String get stockpileItemPowerBank => '移动电源';

  @override
  String get stockpileItemRadio => '便携收音机';

  @override
  String get stockpileItemPortableToilet => '简易厕所';

  @override
  String get stockpileItemToiletPaper => '卫生纸';

  @override
  String get stockpileItemWetWipes => '湿纸巾';

  @override
  String get stockpileItemGarbageBags => '垃圾袋';

  @override
  String get stockpileItemDiapers => '纸尿裤';

  @override
  String get stockpileItemFirstAidKit => '急救包';

  @override
  String get stockpileItemMedicine => '常备药';

  @override
  String get stockpileItemMask => '口罩';

  @override
  String get stockpileItemDisinfectant => '消毒液';

  @override
  String get stockpileItemBackpack => '防灾背包';

  @override
  String get stockpileItemBlanket => '铝箔保温毯';

  @override
  String get stockpileItemGloves => '劳保手套';

  @override
  String get stockpileItemRope => '绳索';

  @override
  String get stockpileItemCash => '现金（含硬币）';

  @override
  String get stockpileItemIdCopy => '身份证件复印件';

  @override
  String get stockpileItemContactMemo => '联系方式备忘';

  @override
  String get stockpileItemCable => '充电线';

  @override
  String get stockpileChooseShop => '选择商店';

  @override
  String get xAccountsTitle => '地方政府灾害信息（X）';

  @override
  String get xAccountsIntro =>
      '由都道府县及国家机关运营的灾害信息账号。官方性已在各机关网站确认。点击将打开外部X。请务必确认运营主体的类别。';

  @override
  String get xAccountsBosaiLink => '查看地方政府灾害信息账号（X）';

  @override
  String xAccountsDetailLink(String pref) {
    return '$pref的灾害信息账号（X）';
  }

  @override
  String get xAccountsSectionPrefectures => '都道府县';

  @override
  String get xAccountsSectionNational => '国家机关';

  @override
  String get xAccountsSectionMunicipalities => '市区町村';

  @override
  String get xAccountsSectionArea => '本地区';

  @override
  String get xAccountsSectionAll => '全部';

  @override
  String get xAccountsEmpty => '无法加载列表';

  @override
  String get xAccountsNotDedicated => '综合账号（非灾害专用）';

  @override
  String get xAccountsTypeOfficial => '地方政府官方';

  @override
  String get xAccountsTypeGovRelated => '地方政府相关设施';

  @override
  String get xAccountsTypeNational => '国家机关（官方）';

  @override
  String get xAccountsTypeCompany => '民营企业';

  @override
  String get xAccountsTypeOrganization => '团体';

  @override
  String get xAccountsTypeIndividual => '个人';

  @override
  String get xAccountsTypeOtherArea => '其他地方政府';

  @override
  String get xAccountsTypeUnknown => '运营主体不明';

  @override
  String detailNotUpdatingSince(String date) {
    return '自$date起图像未更新';
  }

  @override
  String get mapLayerUnderpassTitle => '道路与地下通道积水状况';

  @override
  String get mapLayerUnderpassSubtitle =>
      '基于传感器的可通行／注意／禁止通行（千叶市、埼玉市、柏市、平塚市、静冈市、挂川市、静冈县、福井县、兵库县、加古川市、高松市、佐世保市）';

  @override
  String mapLegendUnderpass(int n) {
    return '道路与地下通道积水状况（$n处）';
  }

  @override
  String mapLegendUnderpassSources(int n) {
    return '来自$n个地方政府的积水传感器信息。打开来源列表';
  }

  @override
  String get underpassLevel0 => '可通行';

  @override
  String get underpassLevel1 => '注意通行';

  @override
  String get underpassLevel2 => '禁止通行／积水';

  @override
  String get underpassLevelUnknown => '不明';

  @override
  String underpassUpdated(String at) {
    return '信息源更新: $at';
  }

  @override
  String get underpassOpenSource => '打开信息源页面';

  @override
  String get underpassNotice => '仅为传感器状态显示，并非视频。实际能否通行请遵循现场道路信息板和交通管制。';

  @override
  String situationUnderpass(String source, String names, String label) {
    return '$source: $names$label';
  }

  @override
  String get mapLayerUnderpassNone => '没有积水状况数据';

  @override
  String get mapLayerRoadRegulationTitle => '道路通行管制（灾害・气象）';

  @override
  String get mapLayerRoadRegulationSubtitle =>
      '来自国土交通省道路信息系统的禁止通行・管制（不含施工。国道・高速・部分县道）';

  @override
  String mapLegendRoadRegulation(int n) {
    return '道路通行管制（$n件）';
  }

  @override
  String get roadRegulationLevel2 => '禁止通行';

  @override
  String get roadRegulationLevel1 => '车道・单侧等管制';

  @override
  String roadRegulationSection(String section) {
    return '区间: $section';
  }

  @override
  String roadRegulationSince(String at) {
    return '管制开始: $at';
  }

  @override
  String get roadRegulationNotice =>
      '国土交通省道路信息系统的管制信息（不含施工管制）。最新情况请以现场标识和交通信息为准。';

  @override
  String get roadRegulationOpenSource => '打开道路信息系统';

  @override
  String get mapLayerRoadRegulationNone => '没有通行管制数据';

  @override
  String get mapLayerRoadClosuresTitle => '道路禁止通行・管制';

  @override
  String get mapLayerRoadClosuresSubtitle =>
      '按原因着色显示（地方政府积水传感器＋国土交通省管制信息，不含施工）';

  @override
  String mapLegendRoadClosures(int n) {
    return '道路禁止通行・管制（$n件）';
  }

  @override
  String get closureCauseFlood => '积水';

  @override
  String get closureCauseLandslide => '塌方';

  @override
  String get closureCauseSnow => '雪';

  @override
  String get closureCauseWeather => '气象';

  @override
  String get closureCauseOther => '其他';

  @override
  String get closureFilterAll => '全部';

  @override
  String get closureLegendNote => '实心＝禁止通行／空心＝管制・注意／小圆点＝传感器正常';

  @override
  String get closureClosed => '禁止通行';

  @override
  String get closureRestricted => '管制・注意';

  @override
  String get closureNormal => '可通行（传感器正常）';

  @override
  String get mapLayerRoadClosuresNone => '没有数据';

  @override
  String get mapLayerTyphoonTitle => '台风信息';

  @override
  String get mapLayerTyphoonSubtitle => '路径预报、预报圆、暴风警戒区';

  @override
  String get mapLayerTyphoonNone => '目前没有发布中的台风或热带低气压';

  @override
  String get mapLegendTyphoonTrack => '路径';

  @override
  String get mapLegendTyphoonForecast => '预报路径';

  @override
  String get mapLegendTyphoonCircle => '台风圈';

  @override
  String get mapLegendTyphoonStorm => '暴风范围·暴风警戒范围';

  @override
  String get mapLegendTyphoonGale => '强风范围';

  @override
  String get mapTyphoonAll => '全部';

  @override
  String typhoonNameNumber(int n) {
    return '台风第$n号';
  }

  @override
  String get typhoonNameTd => '热带低气旋（预计将发展为台风）';

  @override
  String typhoonIntensity(String intensity) {
    return '$intensity';
  }

  @override
  String get typhoonIntensityStrong => '强';

  @override
  String get typhoonIntensityVeryStrong => '非常强';

  @override
  String get typhoonIntensityViolent => '猛烈';

  @override
  String bosaiTyphoonNow(String location, String pressure, String wind) {
    return '$location附近 · 中心气压 ${pressure}hPa · 最大风速 ${wind}m/s';
  }

  @override
  String bosaiTyphoonMoving(String course, String speed, String time) {
    return '向$course移动 ${speed}km/h · $time时';
  }

  @override
  String get bosaiTyphoonShowMap => '在地图上查看路径';

  @override
  String get bosaiTyphoonCamerasNow => '当前位置周边的摄像头';

  @override
  String bosaiTyphoonCamerasAt(int hours) {
    return '$hours小时后临近地区的摄像头';
  }

  @override
  String bosaiTyphoonCamerasTitle(String name, int hours) {
    return '$name $hours小时后周边的摄像头';
  }

  @override
  String get bosaiNoCamerasNearby => '周边没有摄像头';

  @override
  String get bosaiFloodSectionTitle => '指定河川有洪水通知';

  @override
  String bosaiFloodLevel(int n) {
    return '级别$n';
  }

  @override
  String get bosaiFloodKindCaution => '泛滥注意通知';

  @override
  String get bosaiFloodKindWarning => '泛滥警戒通知';

  @override
  String get bosaiFloodKindDanger => '泛滥危险通知';

  @override
  String get bosaiFloodKindOccurred => '泛滥发生信息';

  @override
  String bosaiFloodIssuedAt(String time) {
    return '$time发布';
  }

  @override
  String bosaiRiverCamerasTitle(String river) {
    return '$river的摄像头';
  }

  @override
  String get bosaiRiverNoCameras => '该河流没有登记的摄像头';

  @override
  String bosaiRiverPrefCameras(String pref) {
    return '查看$pref的摄像头';
  }

  @override
  String get mapRouteTooltip => '沿途摄像头';

  @override
  String get mapRouteMenu => '沿途摄像头';

  @override
  String get routeSheetSubtitle => '输入出发地和目的地，仅显示路线附近的摄像头';

  @override
  String get routeOrigin => '出发地（地址·地名）';

  @override
  String get routeDestination => '目的地（地址·地名）';

  @override
  String get routeUseCurrentLocation => '当前位置';

  @override
  String get routeWidthLabel => '距道路的距离';

  @override
  String get routeToHere => '到这里的路线';

  @override
  String get routeSearch => '搜索路线';

  @override
  String get routeNotAvailable => '目前无法搜索路线';

  @override
  String routePlaceNotFound(String query) {
    return '未找到“$query”';
  }

  @override
  String get routeNotFound => '未找到路线';

  @override
  String routeBanner(int count, String km) {
    return '沿途 $count 个 · 约 $km km';
  }

  @override
  String get routeClear => '清除';

  @override
  String get routeListTitle => '沿途摄像头（从出发地起）';

  @override
  String routeAlongKm(String km) {
    return '距出发地 $km km';
  }

  @override
  String get routeNoCameras => '该路线附近没有摄像头';

  @override
  String get routeDisclaimer => '路线仅供参考。驾驶时请勿操作。';

  @override
  String get mapLayerSnowDepthTitle => '积雪深度';

  @override
  String get mapLayerSnowDepthSubtitle => '气象厅解析积雪深度（每小时·冬季）';

  @override
  String get mapLayerSnowfall24hTitle => '24小时降雪量';

  @override
  String get mapLayerSnowfall24hSubtitle => '气象厅解析降雪量（过去24小时·冬季）';

  @override
  String mapLegendSnowDepth(String time) {
    return '积雪深度 $time（cm）';
  }

  @override
  String mapLegendSnowfall24h(String time) {
    return '24小时降雪量 $time（cm）';
  }

  @override
  String get situationTitle => '当前状况';

  @override
  String situationCount(int n) {
    return '$n项';
  }

  @override
  String situationButtonLabel(int count) {
    return '$count条提醒';
  }

  @override
  String situationSpecial(String prefs) {
    return '特别警报: $prefs';
  }

  @override
  String situationDanger(String prefs) {
    return '危险警报（警戒级别4）: $prefs';
  }

  @override
  String situationTyphoon(String name, String location) {
    return '$name $location附近';
  }

  @override
  String situationFlood(String river, String kind) {
    return '洪水预报: $river $kind';
  }

  @override
  String situationQuake(String intensity, String place, String time) {
    return '地震 震度$intensity $place（$time）';
  }

  @override
  String situationMore(int n) {
    return '另有$n项';
  }

  @override
  String get situationSource => '来源：气象厅 · 点击查看详情';

  @override
  String routePickPlaceTitle(String query) {
    return '“$query”的候选';
  }

  @override
  String routeCandidateCamera(String name, String pref) {
    return '$name（摄像头·$pref）';
  }

  @override
  String get bosaiTabSnow => '积雪';

  @override
  String get bosaiSnowNone => '目前没有观测到积雪的地点';

  @override
  String get bosaiSnowUnavailable => '无法获取积雪观测值';

  @override
  String bosaiSnowObservedAt(int month, int day, String hour, String minute) {
    return '（$month/$day $hour:$minute 观测）';
  }

  @override
  String get bosaiSnowDisclaimer => '为AMeDAS及道路管理者观测点的数值，可能与整个地区的积雪情况不同。';

  @override
  String get bosaiSnowTapHint => '点按都道府县可查看各市区町村的观测点。';

  @override
  String bosaiSnowPrefSummary(int cm, String station, int n) {
    return '最深 ${cm}cm（$station）・观测点 $n处';
  }

  @override
  String bosaiSnowDepthCm(int cm) {
    return '积雪深度 ${cm}cm';
  }

  @override
  String bosaiSnow24hCm(int cm) {
    return '24小时降雪量 ${cm}cm';
  }

  @override
  String get bosaiSnowNearbyTitle => '附近观测点的积雪';

  @override
  String get bosaiSnowNoSnowAtPoint => '无积雪';

  @override
  String get bosaiSnowNoData => '缺测';

  @override
  String get bosaiSnowMuniCameras => '查看该市区町村的摄像头';

  @override
  String bosaiSnowPrefCamerasTitle(String pref) {
    return '$pref的摄像头（积雪）';
  }

  @override
  String get mapLayerOldMapTitle => '旧地图（今昔地图）';

  @override
  String get mapLayerOldMapSubtitle => '将明治至平成时期的地形图与现在对比（全国59个地区）';

  @override
  String mapLegendOldMap(String region, String era) {
    return '$region地形图 $era';
  }

  @override
  String get mapOldMapNoRegion => '此处没有旧地图（请移动到有数据的地区）';

  @override
  String get mapOldMapCompareVertical => '左右对比';

  @override
  String get mapOldMapCompareHorizontal => '上下对比';

  @override
  String get mapOldMapCompareOpacity => '透明度对比';

  @override
  String get mapOldMapOldSide => '过去';

  @override
  String get mapOldMapNewSide => '现在';

  @override
  String mapOldMapEraRange(int start, int end) {
    return '$start〜$end年';
  }

  @override
  String mapOldMapEraSingle(int year) {
    return '$year年';
  }

  @override
  String get mapOldMapNoticeTitle => '关于旧地图';

  @override
  String get mapOldMapNoticeBody =>
      '・将“今昔マップ on the web”的旧版地形图叠加在现在的地图上。拖动分界线上的把手即可比较新旧\n・旧地图在部分地点可能有数十米以上的位置偏差\n・仅供了解过去曾是河流或海洋的地方。防灾判断请结合灾害地图及自治体信息确认';

  @override
  String get oldMapDisclaimer => '旧地图可能存在位置偏差。仅作为了解土地形成的参考';

  @override
  String get settingsKjmap => '今昔マップ on the web（旧地图）';

  @override
  String get settingsKjmapNote => '时间序列地形图浏览网站（(C)谷 謙二）。“旧地图”图层的来源';

  @override
  String get waterLevelTitle => '水位';

  @override
  String waterLevelStation(String name, int dist) {
    return '观测站：$name（距摄像头约$dist米）';
  }

  @override
  String waterLevelLatest(String value, String time) {
    return '$value m（$time 现在）';
  }

  @override
  String get waterLevelLoading => '正在获取水位…';

  @override
  String get waterLevelNoData => '无法获取水位数据';

  @override
  String get waterLevelLast48h => '过去48小时的水位';

  @override
  String get waterLevelForecast => '预测';

  @override
  String get waterLevelRsrv => '水防团待命水位';

  @override
  String get waterLevelWarn => '泛滥注意水位';

  @override
  String get waterLevelSpcl => '避难判断水位';

  @override
  String get waterLevelDng => '泛滥危险水位';

  @override
  String get waterLevelSource => '来源：国土交通省“河川防灾信息”';

  @override
  String get waterLevelOpenSite => '在河川防灾信息网站查看';

  @override
  String get waterLevelNote => '水位仅供参考。是否避难请遵从当地政府的避难信息。';

  @override
  String get waterLevelElevationNote => '该观测站的水位以海拔高度（距海平面的高度）表示。';

  @override
  String get settingsDataSaver => '流量节省模式';

  @override
  String get settingsDataSaverSubtitle =>
      '停止图像自动刷新和列表缩略图，以减少流量。选择“自动”时，在设备开启省流量设置或您位于特别警报发布地区时启用。';

  @override
  String get settingsDataSaverAuto => '自动';

  @override
  String get settingsDataSaverOn => '始终开启';

  @override
  String get settingsDataSaverOff => '始终关闭';

  @override
  String get detailDataSaverChip => '流量节省中（自动刷新已关闭）';

  @override
  String get detailDataSaverTapToPlay => '点按播放';

  @override
  String waveTitle(String area) {
    return '浪高预报（$area）';
  }

  @override
  String get waveDayToday => '今天';

  @override
  String get waveDayTomorrow => '明天';

  @override
  String get waveDayAfter => '后天';

  @override
  String waveMeters(String value) {
    return '$value米';
  }

  @override
  String waveUnder(String value) {
    return '不足$value米';
  }

  @override
  String waveThen(String a, String b) {
    return '$a → $b';
  }

  @override
  String waveSometimes(String a, String b) {
    return '$a，时有$b';
  }

  @override
  String waveTemporarily(String a, String b) {
    return '$a，一时$b';
  }

  @override
  String waveSwell(String text) {
    return '$text（伴有海浪）';
  }

  @override
  String waveException(String place, String text) {
    return '但$place：$text';
  }

  @override
  String waveRaw(String raw) {
    return '$raw（日文）';
  }

  @override
  String get waveSource => '来源：气象厅“天气预报”';

  @override
  String get waveNote => '出海前请确认最新的气象和海况信息，并结合现场情况自行判断。';

  @override
  String waveTideTitle(String area) {
    return '海浪与潮位（$area）';
  }

  @override
  String get tideTitle => '潮位';

  @override
  String tideStation(String name, String km) {
    return '潮位：$name（距摄像头约 $km km）';
  }

  @override
  String tideNow(String value, String time) {
    return '当前 $value cm（$time）';
  }

  @override
  String get tideRising => '↑涨潮';

  @override
  String get tideFalling => '↓退潮';

  @override
  String tideHighToday(String list) {
    return '今日满潮 $list';
  }

  @override
  String tideLowToday(String list) {
    return '今日干潮 $list';
  }

  @override
  String tideItem(String time, String value) {
    return '$time $value cm';
  }

  @override
  String get tideAstroNote => '满潮、干潮的时刻与高度为天文潮位（预测值），实际会受天气影响而变化。';

  @override
  String get tideDatum => '潮位为相对于东京湾平均海面（T.P.）的高度。';

  @override
  String get tideDerived => '满潮、干潮及涨退潮由本应用根据日本气象厅的数据计算得出。';

  @override
  String get tideSource => '来源：气象厅“潮位观测信息”';

  @override
  String get pwTitle => '此地点的天气';

  @override
  String get pwSourceShort => '气象厅';

  @override
  String pwObsTime(String time) {
    return '$time观测';
  }

  @override
  String pwNearStation(String name, String km) {
    return '最近的观测点 $name（$km公里）';
  }

  @override
  String pwWindNow(String dir, String v) {
    return '风 $dir ${v}m/s';
  }

  @override
  String pwPrecipNow(String v) {
    return '降雨量 ${v}mm/h';
  }

  @override
  String pwHumidityNow(String v) {
    return '湿度 $v%';
  }

  @override
  String get pwRowRain => '降水量';

  @override
  String get pwRowPop => '降水概率';

  @override
  String get pwCalm => '静风';

  @override
  String get pwDir1 => '北北东';

  @override
  String get pwDir2 => '东北';

  @override
  String get pwDir3 => '东北东';

  @override
  String get pwDir4 => '东';

  @override
  String get pwDir5 => '东南东';

  @override
  String get pwDir6 => '东南';

  @override
  String get pwDir7 => '南南东';

  @override
  String get pwDir8 => '南';

  @override
  String get pwDir9 => '南南西';

  @override
  String get pwDir10 => '西南';

  @override
  String get pwDir11 => '西南西';

  @override
  String get pwDir12 => '西';

  @override
  String get pwDir13 => '西北西';

  @override
  String get pwDir14 => '西北';

  @override
  String get pwDir15 => '北北西';

  @override
  String get pwDir16 => '北';

  @override
  String pwRepTemp(String name) {
    return '气温为代表地点$name的预报';
  }

  @override
  String pwWeekNote(String area, String station) {
    return '一周预报为$area，气温为$station';
  }

  @override
  String pwWeekNoteArea(String area) {
    return '一周预报为$area';
  }

  @override
  String pwWeekNoteNear(String area, String near, String station) {
    return '一周预报为$area，气温今明两天为$near，之后为$station';
  }

  @override
  String get pwSource =>
      '出处：气象厅网站（天气分布预报、区域时间序列预报、府县天气预报、AMeDAS）。天气图标：Meteocons（Bas Milius, MIT）';

  @override
  String pwIssued(String time) {
    return '$time发表';
  }

  @override
  String get pwWeekday1 => '周一';

  @override
  String get pwWeekday2 => '周二';

  @override
  String get pwWeekday3 => '周三';

  @override
  String get pwWeekday4 => '周四';

  @override
  String get pwWeekday5 => '周五';

  @override
  String get pwWeekday6 => '周六';

  @override
  String get pwWeekday7 => '周日';

  @override
  String pwHour(String h) {
    return '$h时';
  }

  @override
  String get pwLevel5 => '特别警报';

  @override
  String get pwLevel4 => '危险警报';

  @override
  String get pwLevel3 => '警报';

  @override
  String get pwLevel2 => '注意报';

  @override
  String pwWarnBadge(String name, String n) {
    return '$name (Lv.$n)';
  }

  @override
  String pwWarnSheetTitle(String city) {
    return '$city的警报和注意报';
  }

  @override
  String get pwWarnOpenTab => '在防灾标签页查看';

  @override
  String get adRemoveLink => '支持开发者，去除广告';

  @override
  String get detailSupportNote => '本应用由个人开发和运营。';

  @override
  String get stockpileIntroBody =>
      '发生大规模灾害后，电力、自来水和物流可能中断，救援物资可能需要数日才能送达。日本政府建议至少储备3天、最好1周的用品。';

  @override
  String get stockpileIntroStep1 => '输入家庭人数和天数，即可了解所需数量';

  @override
  String get stockpileIntroStep2 => '勾选家中已有的物品，即可了解还缺什么';

  @override
  String get stockpileIntroStep3 => '登记保质期后，到期前会提醒您';

  @override
  String get stockpileIntroCta => '请先从水和食品开始确认。';

  @override
  String get catalogLoading => '正在加载摄像头信息…';

  @override
  String get catalogLoadFailed => '无法加载摄像头信息。请检查网络连接后重试。';

  @override
  String get tsunamiCamerasTitle => '海啸预报区沿岸的摄像头';

  @override
  String get tsunamiCamerasNote => '以下是发布对象沿岸附近的摄像头。海中和海岸附近很危险。请勿靠近海岸和河流。';

  @override
  String get tsunamiAreaNoCameras => '该区域沿岸附近没有摄像头';

  @override
  String get tsunamiNoTargets => '目前没有对象区域';

  @override
  String get tsunamiKindMajor => '大海啸警报';

  @override
  String get tsunamiKindWarning => '海啸警报';

  @override
  String get tsunamiKindAdvisory => '海啸注意警报';

  @override
  String get tsunamiKindForecast => '海啸预报（略有海平面变化）';

  @override
  String tsunamiExpectedHeight(String height) {
    return '预计海啸最大高度 $height';
  }

  @override
  String tsunamiHeightM(String h) {
    return '$h米';
  }

  @override
  String tsunamiHeightUnder(String h) {
    return '不到$h米';
  }

  @override
  String tsunamiHeightOver(String h) {
    return '超过$h米';
  }

  @override
  String get tsunamiHeightHuge => '巨大';

  @override
  String get tsunamiHeightHigh => '高';

  @override
  String tsunamiFromCoast(String km) {
    return '距海岸$km公里';
  }

  @override
  String wvTitle(String area) {
    return '大家的天气（$area）';
  }

  @override
  String wvNowCount(int n) {
    return '现在 $n人';
  }

  @override
  String wvMuniCount(String name, int n) {
    return '其中$name $n人';
  }

  @override
  String get wvEmpty => '还没有投票。现在天气如何？';

  @override
  String get wvNow => '现在';

  @override
  String get wvFailed => '投票发送失败';

  @override
  String wvVoteFor(String kind) {
    return '投票：$kind';
  }

  @override
  String get wvSun => '晴';

  @override
  String get wvCloud => '阴';

  @override
  String get wvRain => '雨';

  @override
  String get wvSnow => '雪';

  @override
  String get wvThunder => '雷';

  @override
  String get wvEmptyOther => '该区域还没有投票';

  @override
  String wvHourCount(int h, int n) {
    return '$h点 $n人';
  }

  @override
  String get wvBackToHere => '当前位置';

  @override
  String wvNation(int n) {
    return '全国最近6小时 $n人';
  }
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get appTitle => 'Japan Live Camera Map';

  @override
  String get commonClose => '關閉';

  @override
  String get commonCancel => '取消';

  @override
  String get commonOk => '確定';

  @override
  String get commonNext => '下一步';

  @override
  String get commonSkip => '略過';

  @override
  String get commonCopy => '複製';

  @override
  String get commonShare => '分享';

  @override
  String get commonRetry => '重試';

  @override
  String get commonOpenInSafari => '用 Safari 開啟';

  @override
  String get commonSource => '來源';

  @override
  String commonCameraCount(int count) {
    return '$count 台';
  }

  @override
  String get legalJapaneseAuthoritative => '本日文版為正文，翻譯僅供參考。';

  @override
  String get languageLabel => '語言';

  @override
  String get languageSettingTitle => '語言 / 言語';

  @override
  String get languageNameJa => '日本語（日文）';

  @override
  String get languageNameJaHira => 'やさしい日本語（簡明日文）';

  @override
  String get languageNameEn => 'English（英文）';

  @override
  String get languageFollowSystem => '依裝置設定';

  @override
  String get languageChooseTitle => '選擇語言';

  @override
  String get tabMap => '地圖';

  @override
  String get tabList => '列表';

  @override
  String get tabBosai => '災害快報';

  @override
  String get tabFavorites => '我的最愛';

  @override
  String get tabStockpile => '備災';

  @override
  String get tabSettings => '設定';

  @override
  String get onboardingTitle1 => '從地圖立即找到';

  @override
  String onboardingBody1(String count) {
    return '地圖上顯示全日本超過 $count 台即時攝影機，並依河川、道路、海岸等類別以顏色區分。';
  }

  @override
  String get onboardingTitle2 => '無法顯示的攝影機會自動隱藏';

  @override
  String get onboardingBody2 => '系統會定期自動確認，無法取得影像的攝影機將從地圖上移除，並必定顯示取得時間。';

  @override
  String get onboardingTitle3 => '明確標示來源與授權';

  @override
  String get onboardingBody3 => '所有影像都會與提供者一併顯示。影像的權利歸各提供者所有。';

  @override
  String get onboardingNotifyOptIn => '接收災害通知';

  @override
  String get onboardingNotifyOptInDetail =>
      '當發生震度5弱以上的地震或發布特別警報（全國）時通知您。之後可在設定中變更。';

  @override
  String get onboardingDisclaimerTitle => '使用前的重要提醒';

  @override
  String get onboardingAgreeAndStart => '同意並開始';

  @override
  String get disclaimerText =>
      '攝影機影像僅顯示有限範圍的狀況。受攝影機性能所限，在光線環境或氣象條件不佳時可能不清晰。是否避難，請依水位資訊、氣象警報及地方政府發布的避難資訊判斷。本應用程式僅提供參考資訊。';

  @override
  String get updateRequiredTitle => '需要更新';

  @override
  String updateRequiredBody(String store) {
    return '此版本已停止支援。\n請至 $store 更新至最新版本。';
  }

  @override
  String updateOpenStore(String store) {
    return '開啟 $store';
  }

  @override
  String get categoryRiver => '河川';

  @override
  String get categoryRoad => '道路';

  @override
  String get categoryVolcano => '火山';

  @override
  String get categoryDam => '水壩';

  @override
  String get categoryCoast => '海岸';

  @override
  String get categoryPort => '港灣';

  @override
  String get categoryScenic => '景觀';

  @override
  String get categoryHealing => '療癒';

  @override
  String get categorySky => '天空';

  @override
  String get categoryOther => '其他';

  @override
  String get pref01 => '北海道';

  @override
  String get pref02 => '青森';

  @override
  String get pref03 => '岩手';

  @override
  String get pref04 => '宮城';

  @override
  String get pref05 => '秋田';

  @override
  String get pref06 => '山形';

  @override
  String get pref07 => '福島';

  @override
  String get pref08 => '茨城';

  @override
  String get pref09 => '栃木';

  @override
  String get pref10 => '群馬';

  @override
  String get pref11 => '埼玉';

  @override
  String get pref12 => '千葉';

  @override
  String get pref13 => '東京';

  @override
  String get pref14 => '神奈川';

  @override
  String get pref15 => '新潟';

  @override
  String get pref16 => '富山';

  @override
  String get pref17 => '石川';

  @override
  String get pref18 => '福井';

  @override
  String get pref19 => '山梨';

  @override
  String get pref20 => '長野';

  @override
  String get pref21 => '岐阜';

  @override
  String get pref22 => '靜岡';

  @override
  String get pref23 => '愛知';

  @override
  String get pref24 => '三重';

  @override
  String get pref25 => '滋賀';

  @override
  String get pref26 => '京都';

  @override
  String get pref27 => '大阪';

  @override
  String get pref28 => '兵庫';

  @override
  String get pref29 => '奈良';

  @override
  String get pref30 => '和歌山';

  @override
  String get pref31 => '鳥取';

  @override
  String get pref32 => '島根';

  @override
  String get pref33 => '岡山';

  @override
  String get pref34 => '廣島';

  @override
  String get pref35 => '山口';

  @override
  String get pref36 => '德島';

  @override
  String get pref37 => '香川';

  @override
  String get pref38 => '愛媛';

  @override
  String get pref39 => '高知';

  @override
  String get pref40 => '福岡';

  @override
  String get pref41 => '佐賀';

  @override
  String get pref42 => '長崎';

  @override
  String get pref43 => '熊本';

  @override
  String get pref44 => '大分';

  @override
  String get pref45 => '宮崎';

  @override
  String get pref46 => '鹿兒島';

  @override
  String get pref47 => '沖繩';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsSupportTitle => '支持開發者';

  @override
  String get settingsSupportBody => '從一罐咖啡（¥200）開始。請支持個人開發持續下去';

  @override
  String get settingsSupportButton => '支持';

  @override
  String get settingsSectionNotify => '災害通知';

  @override
  String get settingsQuakeTitle => '震度5弱以上的地震';

  @override
  String get settingsQuakeSubtitleOff => '發生大地震時通知您，並引導至周邊的攝影機';

  @override
  String settingsQuakeSubtitleOn(String level) {
    return '通知等級：$level';
  }

  @override
  String get settingsWarningTitle => '特別警報';

  @override
  String get settingsWarningSubtitle => '發布大雨、暴風、暴潮等特別警報時通知您';

  @override
  String get settingsSnowWarningSubtitle => '所選地區發布時通知您';

  @override
  String get settingsSnowAreaWholePref => '整個都道府縣';

  @override
  String get settingsSnowAreaHint => '可選擇整個都道府縣或市區町村。未選擇任何項目時，通知範圍為全日本';

  @override
  String get settingsNotifyArea => '通知的地區';

  @override
  String get settingsNotifyAreaAll => '全日本';

  @override
  String settingsNotifyAreaSummary(String first, int count) {
    return '$first 等 $count 個地區';
  }

  @override
  String get settingsNotifyAreaHint => '僅通知所選都道府縣的警報。未選擇任何項目時，通知範圍為全日本';

  @override
  String get settingsNotifyAreaResetAll => '恢復為全日本';

  @override
  String get settingsNotifyLevel => '通知的等級';

  @override
  String get settingsNotifyLevelSpecialOnly => '僅特別警報（等級5）';

  @override
  String get settingsNotifyLevelDangerUp => '危險警報以上（等級4以上）';

  @override
  String get settingsNotifyLevelNote => '危險警報是相當於大雨、洪水、暴潮、土石流警戒等級4的發布';

  @override
  String get settingsNotifyDelayNote => '※通知可能比氣象廳發布晚 5～15 分鐘左右，無法取代緊急地震速報';

  @override
  String get settingsNotifyDenied => '尚未允許通知。請於裝置的「設定」App 中允許通知';

  @override
  String get settingsSectionData => '資料取得';

  @override
  String get settingsWifiOnly => '僅在 Wi-Fi 連線時取得影像';

  @override
  String get settingsWifiOnlySubtitle => '可節省行動網路用量（地圖與攝影機列表仍會顯示）';

  @override
  String get settingsClearCache => '清除快取';

  @override
  String get settingsClearCacheSubtitle => '刪除攝影機列表等已儲存的資料並重新取得';

  @override
  String get settingsClearCacheDone => '已清除快取並重新取得資料';

  @override
  String get settingsSectionFilterDefaults => '篩選的預設值';

  @override
  String get settingsShowWorld => '顯示海外的攝影機';

  @override
  String get settingsVideoOnly => '僅影片攝影機';

  @override
  String get settingsHideUncertain => '隱藏位置不明確的攝影機';

  @override
  String get settingsHideUncertainSubtitle => '隱藏黃色外框的圖釘（大致位置／代表點）';

  @override
  String get settingsFilterDefaultsNote => '此處的設定會成為下次啟動時的初始狀態（也可從地圖圖例暫時變更）';

  @override
  String get settingsSectionRequest => '攝影機的新增與移除申請';

  @override
  String get settingsRequestForm => '諮詢・申請表單';

  @override
  String get settingsRequestFormSubtitle =>
      '申請新增攝影機或要求移除刊登請由此進入（免登入）。設置者與營運者提出的移除申請將儘速處理';

  @override
  String get settingsSectionLicense => '來源・授權';

  @override
  String get settingsAttributionList => '來源・授權一覽';

  @override
  String get settingsAttributionListSubtitle => '攝影機影像提供者的一覽';

  @override
  String get settingsTerms => '使用條款';

  @override
  String get settingsPrivacy => '隱私權政策';

  @override
  String get settingsLegalJapaneseOnly => '使用條款與隱私權政策的內文僅有日文版（以日文為正文）';

  @override
  String get settingsSectionAbout => '關於本應用程式';

  @override
  String get settingsVersion => '版本';

  @override
  String get settingsInvite => '邀請朋友';

  @override
  String settingsInviteSubtitle(String store) {
    return '以 QR 碼或連結分享 $store 頁面';
  }

  @override
  String settingsInviteDialogBody(String store) {
    return '掃描 QR 碼或傳送連結，\n即可開啟 $store 的應用程式頁面';
  }

  @override
  String get settingsInviteShareText => 'Japan Live Camera Map - 河川、道路、防災';

  @override
  String get settingsLinkCopied => '已複製連結';

  @override
  String get settingsReview => '為應用程式評分';

  @override
  String settingsReviewSubtitle(String store) {
    return '在 $store 撰寫評論';
  }

  @override
  String get settingsOtherApps => '開發者的其他應用程式';

  @override
  String get settingsShowMoreApps => '查看其他應用程式';

  @override
  String get settingsSectionDisclaimer => '免責聲明';

  @override
  String get settingsOssLicenses => '開放原始碼授權';

  @override
  String get settingsNotifyDiag => '通知診斷';

  @override
  String get settingsNotifyDiagSubtitle => '通知未送達時的狀態確認';

  @override
  String get settingsNotifyDiagUnlocked => '已顯示通知診斷（位於災害通知項目內）';

  @override
  String settingsNotifyPermission(String value) {
    return '通知權限：$value';
  }

  @override
  String settingsNotifyApns(String value) {
    return 'APNs 權杖：$value';
  }

  @override
  String get settingsNotifyFcm => 'FCM 權杖：';

  @override
  String get settingsCopyToken => '複製權杖';

  @override
  String get settingsTokenCopied => '已複製 FCM 權杖';

  @override
  String get settingsCrashDiag => '當機診斷資料';

  @override
  String get settingsCrashDiagSubtitle => '顯示並複製強制結束的紀錄（MetricKit）';

  @override
  String get settingsCrashDiagNone => '目前尚無診斷資料';

  @override
  String get settingsCrashDiagNoneHint => '目前尚無診斷資料。\n當機後重新啟動應用程式便會留下紀錄';

  @override
  String get settingsCopyFullText => '複製全文';

  @override
  String get settingsJsonCopied => '已複製診斷 JSON';

  @override
  String get attributionScreenTitle => '來源・授權一覽';

  @override
  String get attributionOpenYoutube => '在 YouTube 查看提供者';

  @override
  String get attributionOpenSite => '開啟提供者的網站';

  @override
  String listTitle(int count) {
    return '列表（$count）';
  }

  @override
  String get listSearchHint => '以攝影機、河川、路線名稱搜尋';

  @override
  String get listEmpty => '沒有符合條件的攝影機';

  @override
  String get listRanking => '排行榜';

  @override
  String get viewHistoryTitle => '瀏覽紀錄';

  @override
  String get viewHistoryEmpty => '尚無瀏覽紀錄。\n開啟攝影機後會記錄在這裡。';

  @override
  String get viewHistoryNote => '僅儲存在本裝置上。依最新順序最多保留500台。';

  @override
  String get viewHistoryClearConfirm => '要刪除全部瀏覽紀錄嗎？';

  @override
  String favoritesTitle(int count) {
    return '我的最愛（$count）';
  }

  @override
  String get favoritesEmpty => '尚未加入任何最愛。\n在地圖上開啟攝影機並點選★即可加入。';

  @override
  String get favoritesEmptyFiltered => '沒有符合篩選條件的最愛';

  @override
  String get favoritesSort => '排序';

  @override
  String get favoritesSortNewest => '依加入時間由新到舊';

  @override
  String get favoritesSortOldest => '依加入時間由舊到新';

  @override
  String get favoritesSortName => '依名稱';

  @override
  String get favoritesSortCategory => '依類別';

  @override
  String get favoritesToggleView => '切換顯示';

  @override
  String get favoritesRefreshAll => '全部更新（每次 3 台依序取得）';

  @override
  String get favoritesVideoOnly => '僅影片';

  @override
  String get favoritesSortCustom => '自訂順序';

  @override
  String get favoritesReorder => '調整順序（拖曳）';

  @override
  String get favoritesReorderTitle => '調整收藏順序';

  @override
  String get favoritesReorderDone => '完成';

  @override
  String get favoritesReorderHint => '按住右側的把手上下拖曳。主畫面小工具也會依此順序顯示。';

  @override
  String get rankingTitle => '全日本排行榜';

  @override
  String get rankingModeNow => '現在熱門（24 小時 TOP10）';

  @override
  String get rankingModeWeek => '熱門觀看（7 天 TOP30）';

  @override
  String get rankingModeFavorites => '收藏最多（TOP20）';

  @override
  String get rankingNote => '依據所有使用者的匿名統計製作的排行榜（每日更新）';

  @override
  String get rankingEmpty => '尚無統計資料（每日更新一次）';

  @override
  String get rankingPreparing => '全日本排行榜準備中。\n統計每 3 小時進行一次。';

  @override
  String get rankingFetchFailed => '取得失敗';

  @override
  String rankingFetchFailedHttp(int code) {
    return '取得失敗（HTTP $code）';
  }

  @override
  String get rankingUnitViews => '次';

  @override
  String get rankingUnitFavorites => '件';

  @override
  String get detailLive => '直播中';

  @override
  String get detailLiveOffline => '目前未直播';

  @override
  String get detailLiveOfflineHint => '此頻道目前沒有直播（如營業時間外）。開始直播後會自動顯示。';

  @override
  String get detailTimeUnknown => '取得時間不明';

  @override
  String detailRefreshEvery(int sec) {
    return '每 $sec 秒更新';
  }

  @override
  String detailRefreshIn(int sec) {
    return '$sec 秒';
  }

  @override
  String get detailRefreshNow => '更新';

  @override
  String get detailPosRepresentative => '位置為廣域的代表點';

  @override
  String get detailPosApprox => '位置為大致位置';

  @override
  String get detailNotUpdating => '影像未更新';

  @override
  String get detailWorld => '日本境外';

  @override
  String get detailCategoryAndPlace => '類別・位置';

  @override
  String get detailOpenMap => '在地圖上查看';

  @override
  String get detailHotelsTitle => '尋找附近住宿';

  @override
  String get detailOpenSourceSite => '查看來源網站';

  @override
  String get detailOpenYoutube => '在 YouTube 觀看';

  @override
  String get detailOpenChannel => '查看頻道頁面';

  @override
  String get detailOpenOriginalPage => '在原始頁面觀看';

  @override
  String get detailWatchVideo => '觀看影片';

  @override
  String get detailReportProblem => '回報這台攝影機的問題';

  @override
  String get detailNearby => '周邊的攝影機';

  @override
  String detailDistanceKm(String km) {
    return '約 $km 公里';
  }

  @override
  String get detailWifiOnlyBlocked => '依您的設定，僅在 Wi-Fi 連線時取得影像';

  @override
  String get detailNoImage => '目前無法取得影像';

  @override
  String get detailEmbedBlockedYoutube => '依提供者的設定，\n此影片無法在應用程式內播放';

  @override
  String get detailEmbedBlockedPage => '依提供者的使用條件，\n無法在應用程式內顯示';

  @override
  String get detailIHighwayTitle => '在 NEXCO 官方「iHighway」\n查看即時攝影機';

  @override
  String get detailIHighwayBody => '點選後會以應用程式內建瀏覽器開啟官方網站，\n並自動移動至這台攝影機的位置';

  @override
  String get detailIHighwayHost => 'ihighway.jp（NEXCO 官方）';

  @override
  String get detailMapTileGsi => '地理院圖磚';

  @override
  String get elevationLoading => '海拔 …';

  @override
  String elevationValue(String value, String source) {
    return '海拔 $value（$source）';
  }

  @override
  String timeTakenAt(String time, String relative) {
    return '$time 取得$relative';
  }

  @override
  String get timeRelJustNow => '（剛剛）';

  @override
  String timeRelMinutes(int n) {
    return '（$n 分鐘前）';
  }

  @override
  String timeRelHours(int n) {
    return '（$n 小時前）';
  }

  @override
  String timeMonthDay(int month, int day) {
    return '$month 月 $day 日';
  }

  @override
  String get intensity5Lower => '5弱';

  @override
  String get intensity5Upper => '5強';

  @override
  String get intensity6Lower => '6弱';

  @override
  String get intensity6Upper => '6強';

  @override
  String get quakeLevel5Lower => '震度5弱以上';

  @override
  String get quakeLevel5Upper => '震度5強以上';

  @override
  String get quakeLevel6Lower => '震度6弱以上';

  @override
  String get warning02 => '暴風雪警報';

  @override
  String get warning03 => '大雨警報';

  @override
  String get warning04 => '洪水警報';

  @override
  String get warning05 => '暴風警報';

  @override
  String get warning06 => '大雪警報';

  @override
  String get warning07 => '海浪警報';

  @override
  String get warning08 => '暴潮警報';

  @override
  String get warning09 => '土石流警報';

  @override
  String get warning43 => '大雨危險警報';

  @override
  String get warning44 => '洪水危險警報';

  @override
  String get warning48 => '暴潮危險警報';

  @override
  String get warning49 => '土石流危險警報';

  @override
  String get warning32 => '暴風雪特別警報';

  @override
  String get warning33 => '大雨特別警報';

  @override
  String get warning34 => '洪水特別警報';

  @override
  String get warning35 => '暴風特別警報';

  @override
  String get warning36 => '大雪特別警報';

  @override
  String get warning37 => '海浪特別警報';

  @override
  String get warning38 => '暴潮特別警報';

  @override
  String get warning39 => '土石流特別警報';

  @override
  String get advisory10 => '大雨注意報';

  @override
  String get advisory12 => '大雪注意報';

  @override
  String get advisory13 => '風雪注意報';

  @override
  String get advisory14 => '閃電注意報';

  @override
  String get advisory15 => '強風注意報';

  @override
  String get advisory16 => '浪高注意報';

  @override
  String get advisory17 => '融雪注意報';

  @override
  String get advisory18 => '洪水注意報';

  @override
  String get advisory19 => '暴潮注意報';

  @override
  String get advisory20 => '濃霧注意報';

  @override
  String get advisory21 => '乾燥注意報';

  @override
  String get advisory22 => '雪崩注意報';

  @override
  String get advisory23 => '低溫注意報';

  @override
  String get advisory24 => '結霜注意報';

  @override
  String get advisory25 => '結冰注意報';

  @override
  String get advisory26 => '積雪注意報';

  @override
  String get advisory29 => '土石流注意報';

  @override
  String get mapLocationDenied => '尚未允許使用定位資訊（可從設定變更）';

  @override
  String get mapLocationFailed => '無法取得目前位置';

  @override
  String get mapLegendTitle => '篩選攝影機';

  @override
  String get mapLegendSearchHint => '以攝影機、營運者、河川／路線名稱搜尋';

  @override
  String get mapFilterFavoritesOnly => '僅我的最愛';

  @override
  String get mapFilterOkOnly => '僅顯示目前有影像的';

  @override
  String get mapFilterIntro => '變更會立即套用。圖層不會改變。';

  @override
  String get mapFilterBackToMap => '回到地圖';

  @override
  String get mapLegendLiveDot => '紅點 = 影片（直播）';

  @override
  String get mapLegendUncertain => '黃色外框 = 位置未確定（大致位置／代表點）';

  @override
  String get mapLegendFrozen => '半透明 = 影像長時間未更新';

  @override
  String get mapLegendFavorite => '金色星號 = 已加入最愛';

  @override
  String get mapLegendCluster => '數字圓圈 = 周邊攝影機的集合（點選可放大）';

  @override
  String get mapSearchTitle => '搜尋地名・攝影機';

  @override
  String get mapSearchHint => '地名・地址・攝影機名稱（例：澀谷、隅田川）';

  @override
  String get mapSearchNotFound => '找不到結果。請改以地名、地址或攝影機名稱試試';

  @override
  String get mapSearchSectionCameras => '攝影機';

  @override
  String get mapSearchSectionPlaces => '地點';

  @override
  String get placeSearchBack => '返回';

  @override
  String get placeSearchClear => '清除';

  @override
  String get placeSearchFillTooltip => '將該建議填入搜尋框';

  @override
  String get placeSearchClearAll => '全部刪除';

  @override
  String get placeSearchClearAllConfirm => '要刪除全部搜尋記錄嗎？';

  @override
  String get placeSearchRemoveOne => '從記錄中刪除';

  @override
  String get placeSearchRecentTitle => '最近搜尋';

  @override
  String mapPointCameras(int count) {
    return '此地點的攝影機（$count 台）';
  }

  @override
  String mapFilteredCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '篩選中 $countString 台';
  }

  @override
  String mapTotalCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString 台';
  }

  @override
  String get mapCountLoading => '載入中…';

  @override
  String get mapCountNoMatch => '沒有符合條件的攝影機';

  @override
  String get mapClearFilters => '清除';

  @override
  String get mapLayersTooltip => '地圖圖層';

  @override
  String get mapPanelSearchHint => '以地名・攝影機名稱搜尋';

  @override
  String get mapPanelRoute => '路線';

  @override
  String get mapPanelLayers => '圖層';

  @override
  String get mapPanelLayersOn => '圖層 已開啟';

  @override
  String get mapPanelFilter => '篩選';

  @override
  String mapPanelFilterCount(int count) {
    return '篩選 $count';
  }

  @override
  String get mapPanelMore => '更多';

  @override
  String get mapPanelMoreTitle => '地圖操作';

  @override
  String get mapPanelMoreSubtitle => '前往常去的地點與即將經過的道路';

  @override
  String get mapZoomIn => '放大';

  @override
  String get mapZoomOut => '縮小';

  @override
  String get mapMyLocation => '目前位置';

  @override
  String get mapSheetTitle => '圖層與篩選';

  @override
  String mapSheetLayerPrefix(String name) {
    return '圖層: $name';
  }

  @override
  String get bosaiTitle => '災害快報';

  @override
  String get bosaiTabQuake => '地震・海嘯';

  @override
  String get bosaiTabWarning => '氣象警報';

  @override
  String get bosaiTabHeat => '中暑';

  @override
  String get bosaiWarnHereTitle => '目前位置的警報與注意報';

  @override
  String get bosaiWarnHereNone => '沒有發布中的警報與注意報';

  @override
  String get bosaiWarnHereUnavailable => '無法取得目前位置的警報與注意報';

  @override
  String get bosaiNoWarnings => '目前沒有發布中的警報與注意報';

  @override
  String get bosaiWarningNoteNone => '來源：氣象廳。目前沒有發布警報與特別警報。僅發布注意報的地區可從上方列表確認。';

  @override
  String get bosaiWarningNote => '來源：氣象廳 氣象警報・注意報。點選後會顯示該都道府縣的攝影機列表。';

  @override
  String bosaiAdvisoryRegions(int count) {
    return '發布注意報中的地區（$count 個都道府縣）';
  }

  @override
  String bosaiWarningAreasTitle(String pref) {
    return '$pref的警報發布地區';
  }

  @override
  String bosaiAdvisoryAreasTitle(String pref) {
    return '$pref的注意報發布地區';
  }

  @override
  String get bosaiMuniNote => '來源：氣象廳。點選後會顯示該市區町村的攝影機列表';

  @override
  String get bosaiMuniFetchFailed => '無法取得發布區域的詳細資訊';

  @override
  String get bosaiMuniNone => '目前沒有發布中的市區町村';

  @override
  String bosaiCameraCount(int count) {
    return '攝影機 $count 台';
  }

  @override
  String get bosaiNoCamera => '無攝影機';

  @override
  String bosaiMuniCamerasTitle(String name) {
    return '$name的攝影機（警報發布中）';
  }

  @override
  String get settingsJmaDictionary => '關於防災用語的翻譯';

  @override
  String get settingsJmaDictionaryNote =>
      '警報名稱、注意報名稱與震度等各語言譯文，均依循氣象廳「氣象資訊等多語言辭典」。來源：氣象廳網站';

  @override
  String get hazardFloodTitle => '洪水淹水預想區域（假設最大規模）';

  @override
  String get hazardLandslideTitle => '土砂災害警戒區域（崖崩·土石流·地滑）';

  @override
  String get hazardTsunamiTitle => '海嘯淹水預想';

  @override
  String get hazardHightideTitle => '暴潮淹水預想區域';

  @override
  String get hazardLandslideSteepSlope => '陡坡地';

  @override
  String get hazardLandslideDebrisFlow => '土石流';

  @override
  String get hazardLandslideSlide => '地滑';

  @override
  String get hazardDisclaimer => '最新且詳細的資訊請確認各市町村的災害潛勢地圖。避難判斷請依循地方政府發布的避難資訊';

  @override
  String get facilityKindWater => '供水據點・緊急供水設施';

  @override
  String get facilityKindStock => '防災儲備倉庫';

  @override
  String get facilityKindFireWater => '消防水源（消防栓・防火水槽）';

  @override
  String get facilityKindWaterShort => '供水據點';

  @override
  String get facilityKindStockShort => '防災儲備倉庫';

  @override
  String get facilityKindFireWaterShort => '消防水源';

  @override
  String get facilityDisclaimer => '僅限有公開資料的地方政府。最新資訊請洽各地方政府';

  @override
  String get facilityNoData => '此地區尚無資料';

  @override
  String get shelterHazardFlood => '洪水';

  @override
  String get shelterHazardSediment => '土石流';

  @override
  String get shelterHazardHightide => '暴潮';

  @override
  String get shelterHazardEarthquake => '地震';

  @override
  String get shelterHazardTsunami => '海嘯';

  @override
  String get shelterHazardFire => '火災';

  @override
  String get shelterHazardInlandFlood => '內澇';

  @override
  String get shelterHazardVolcano => '火山';

  @override
  String get shelterDisclaimer => '最新且詳細的狀況請洽各市町村';

  @override
  String get riskLandTitle => '土石流危險分布圖';

  @override
  String get riskInundTitle => '淹水危險分布圖';

  @override
  String get riskFloodTitle => '洪水危險分布圖';

  @override
  String get riskLandSubtitle => '土石流災害的危險度（1 公里網格・每 10 分鐘更新）';

  @override
  String get riskInundSubtitle => '淹水災害的危險度（1 公里網格・每 10 分鐘更新）';

  @override
  String get riskFloodSubtitle => '洪水災害的危險度（依河川・每 10 分鐘更新）';

  @override
  String get riskLevelWatch => '留意後續資訊';

  @override
  String get riskLevelCaution => '注意';

  @override
  String get riskLevelWarning => '警戒';

  @override
  String get riskLevelDanger => '危險';

  @override
  String get riskLevelCritical => '災害逼近';

  @override
  String get wbgtLevelDanger => '危險';

  @override
  String get wbgtLevelSevereWarning => '嚴重警戒';

  @override
  String get wbgtLevelWarning => '警戒';

  @override
  String get wbgtLevelCaution => '注意';

  @override
  String get wbgtLevelSafe => '大致安全';

  @override
  String get heatAlertSpecial => '中暑特別警報';

  @override
  String get heatAlertSpecialPending => '中暑特別警報（判定中）';

  @override
  String get heatAlertWarning => '中暑警報';

  @override
  String get heatAlertDisclaimer => '本資訊僅供參考。正式發布內容請確認中暑預防資訊網站等';

  @override
  String get languageNameZhHans => '简体中文';

  @override
  String get languageNameZhHant => '繁體中文';

  @override
  String get languageNameKo => '한국어（韓文）';

  @override
  String get languageNameVi => 'Tiếng Việt（越南文）';

  @override
  String get mapLayerPanelSubtitle => '地圖上僅能疊加顯示一種圖層';

  @override
  String get mapControllerExpand => '展開';

  @override
  String get mapControllerCollapse => '收合';

  @override
  String get mapLayerNone => '不顯示';

  @override
  String get mapLayerSectionWeather => '氣象';

  @override
  String get mapLayerRainRadarTitle => '雨雲雷達（現在）';

  @override
  String get mapLayerRainRadarSubtitle => '高清降水即時預測・每 5 分鐘更新';

  @override
  String get mapLayerQuakesTitle => '震源';

  @override
  String get mapQuakePeriodLabel => '震源時段';

  @override
  String get mapQuakePeriodDay => '24 小時';

  @override
  String get mapQuakePeriodWeek => '7 天';

  @override
  String get mapQuakePeriodMonth => '30 天';

  @override
  String get mapLayerRain24hTitle => '24 小時降雨量';

  @override
  String get mapLayerRain24hSubtitle => '氣象廳的解析雨量（面）＋放大後顯示 AMeDAS 觀測值';

  @override
  String get mapLayerSectionHazard => '災害潛勢地圖';

  @override
  String get mapLayerSectionOther => '其他';

  @override
  String get mapHazardLandslideSubtitle => '陡坡地・土石流・地滑（黃＝警戒區域／紅＝特別警戒區域）';

  @override
  String get mapHazardDepthSubtitle => '以顏色區分顯示預想的淹水深度';

  @override
  String get mapShelterTitle => '避難場所';

  @override
  String get mapLayerShelterTitle => '避難場所（指定緊急避難場所・指定避難所）';

  @override
  String get mapLayerShelterSubtitle => '放大後顯示。可依災害種類篩選';

  @override
  String get mapFacilityTitle => '防災據點';

  @override
  String get mapLayerFacilityTitle => '防災據點（供水據點・防災儲備倉庫）';

  @override
  String get mapLayerFacilitySubtitle => '放大後顯示。可依種類篩選';

  @override
  String mapQuakeNearbyTitle(int count) {
    return '這附近的地震 $count 件';
  }

  @override
  String get mapQuakeUnknownPlace => '震源（詳細尚未發布）';

  @override
  String mapQuakeMaxIntensity(String value) {
    return '最大震度$value';
  }

  @override
  String mapNearbyCamerasTitle(String name) {
    return '$name 周邊的攝影機';
  }

  @override
  String get mapQuakeTapHint => '點選可在地圖上顯示各地震度。點選攝影機圖示可查看周邊（50 公里以內）的即時攝影機';

  @override
  String get mapQuakeShowIntensity => '在地圖上顯示各地震度';

  @override
  String get mapQuakeNearbyCameras => '周邊即時攝影機（50 公里以內）';

  @override
  String mapQuakeDepth(int km) {
    return '深度約 $km 公里';
  }

  @override
  String get mapQuakeDepthShallow => '極淺';

  @override
  String get mapQuakeBack => '返回震源列表';

  @override
  String mapQuakeIntensityLegend(String place) {
    return '$place 各地震度';
  }

  @override
  String get mapQuakeIntensityNone => '此次地震的各地震度尚未發布';

  @override
  String get mapQuakeIntensityLoading => '正在取得各地震度…';

  @override
  String get mapQuakeIntensityNote => '縮小時依地區顯示，放大後依市區町村與觀測點顯示震度';

  @override
  String get bosaiQuakeShowMap => '在地圖上查看各地震度';

  @override
  String get mapShelterNoticeTitle => '關於避難場所圖層';

  @override
  String get mapShelterNoticeBody =>
      '・「指定緊急避難場所」是為了保護生命、躲避災害危險而前往的場所；「指定避難所」則是可停留一段時間的設施（以雙框顯示）\n・指定緊急避難場所是依災害種類個別指定的，因此依災害種類不同，可能無法前往避難\n・因資訊由各市町村提供，可能並非最新，也可能有未刊載的場所。正確資訊請洽該市町村確認';

  @override
  String get mapShelterHazardAll => '全部';

  @override
  String get mapShelterDesignated => '指定避難所';

  @override
  String get mapShelterHazardsLabel => '對應的災害種類';

  @override
  String get mapOpenRoute => '用 Google 地圖查看路線';

  @override
  String get mapNearbyCamerasButton => '周邊的即時攝影機';

  @override
  String get mapFacilityNoticeTitle => '關於防災據點圖層';

  @override
  String get mapFacilityNoticeBody =>
      '・本圖層彙整了各地方政府以開放資料公開的「緊急供水設施」「儲備倉庫」「消防水源設施」清單。僅包含有公開資料的地方政府，並未涵蓋全日本\n・消防栓與防火水槽是供消防活動使用的設備，並非供一般民眾使用\n・供水據點是在災害發生時才開設，平時不一定能取得供水\n・更新時期因地方政府而異。正確資訊請洽各地方政府確認';

  @override
  String mapFacilityOwner(String owner) {
    return '提供：$owner';
  }

  @override
  String get mapFacilityGeocodedNote => '這是依地址推估的位置（可能與實際地點有落差）';

  @override
  String get mapFacilitySourceDataset => '來源（資料集）';

  @override
  String mapNowcastSpanHours(String value) {
    return '$value 小時';
  }

  @override
  String mapNowcastSpanMinutes(int value) {
    return '$value 分鐘';
  }

  @override
  String get mapNowcastNow => '現在（實測）';

  @override
  String get mapNowcastForecastHourly => '預報・1 小時雨量';

  @override
  String get mapNowcastForecast => '預測';

  @override
  String mapNowcastAfter(String span, String kind) {
    return '$span後（$kind）';
  }

  @override
  String mapNowcastBefore(String span) {
    return '$span前（實測）';
  }

  @override
  String get mapNowcastBackToNow => '回到現在';

  @override
  String get mapNowcastNowMarker => '▲ 現在';

  @override
  String mapNowcastLast(String label) {
    return '$label（6 小時後）';
  }

  @override
  String mapLegendRainRadar(String label) {
    return '雨雲雷達 $label';
  }

  @override
  String mapLegendRainRadarKind(String label, String kind) {
    return '雨雲雷達 $label（$kind）';
  }

  @override
  String get mapLegendRainWeak => '弱';

  @override
  String mapLegendQuakes(String period, int count) {
    return '震源 $period（$count 件）';
  }

  @override
  String mapLegendIntensity(String value) {
    return '震度$value';
  }

  @override
  String get mapLegendIntensity6Up => '6弱～';

  @override
  String mapLegendRain24h(String label) {
    return '24 小時降雨量 $label';
  }

  @override
  String mapLegendRain24hZoom(String label) {
    return '24 小時降雨量 $label（放大顯示觀測值）';
  }

  @override
  String mapLegendLandslide(String title) {
    return '$title（警戒／特別警戒）';
  }

  @override
  String get mapLegendShelterZoomIn => '避難場所（放大後顯示避難場所）';

  @override
  String mapLegendShelter(int count) {
    return '避難場所（$count 件）';
  }

  @override
  String mapLegendShelterCluster(int count) {
    return '避難場所（$count 件・合併顯示）';
  }

  @override
  String mapLegendShelterHazard(String hazard, int count) {
    return '避難場所・$hazard（$count 件）';
  }

  @override
  String mapLegendShelterHazardCluster(String hazard, int count) {
    return '避難場所・$hazard（$count 件・合併顯示）';
  }

  @override
  String get mapLegendShelterEmergency => '指定緊急避難場所';

  @override
  String get mapLegendShelterDesignated => '雙框＝指定避難所';

  @override
  String get mapLegendFacilityZoomIn => '防災據點（放大後顯示防災據點）';

  @override
  String mapLegendFacilityNoData(String message) {
    return '防災據點（$message）';
  }

  @override
  String mapLegendFacility(int count) {
    return '防災據點（$count 件）';
  }

  @override
  String mapLegendFacilityCluster(int count) {
    return '防災據點（$count 件・合併顯示）';
  }

  @override
  String get mapLegendFetchFailed => '無法取得';

  @override
  String get mapShelterFetchFailed => '無法取得避難場所（點選可重試）';

  @override
  String get mapFacilityFetchFailed => '無法取得防災據點（點選可重試）';

  @override
  String mapRainTooltip(String name, String mm) {
    return '$name 24 小時 ${mm}mm';
  }

  @override
  String get bosaiFetchFailedPull => '取得失敗（下拉可重新取得）';

  @override
  String get bosaiTsunamiInfo => '海嘯訊息';

  @override
  String get bosaiUnknownPlace => '不明';

  @override
  String bosaiFetchFailedDetail(String error) {
    return '取得失敗（$error）';
  }

  @override
  String get bosaiTimeJustNow => '剛剛';

  @override
  String bosaiTimeMinutesAgo(int n) {
    return '$n 分鐘前';
  }

  @override
  String bosaiTimeHoursAgo(int n) {
    return '$n 小時前';
  }

  @override
  String bosaiTimeMonthDayHour(int month, int day, int hour) {
    return '$month 月 $day 日 $hour 時左右';
  }

  @override
  String bosaiQuakeIntensityTitle(String place) {
    return '$place的震度';
  }

  @override
  String bosaiNearbyCamerasTitle(String place) {
    return '$place周邊的攝影機';
  }

  @override
  String get bosaiQuakeEmpty => '最近 72 小時內沒有地震資訊';

  @override
  String bosaiQuakeAsOf(String time) {
    return '（$time 時點・由新到舊）';
  }

  @override
  String bosaiQuakeNote(String at) {
    return '來源：氣象廳 地震資訊（最近 72 小時）$at。點選後會顯示感受到搖晃的市區町村的即時攝影機列表（若無各市區町村的震度，則顯示震源周邊）。';
  }

  @override
  String get bosaiBadgeTsunami => '海嘯';

  @override
  String bosaiBadgeIntensity(String value) {
    return '震度\n$value';
  }

  @override
  String bosaiMuniObserved(int count) {
    return '於 $count 個市區町村觀測到';
  }

  @override
  String bosaiWarningStaleAt(String time) {
    return '無法取得最新資訊（顯示的是 $time 時點的資訊）';
  }

  @override
  String bosaiWarningAsOf(String time) {
    return '$time 時點';
  }

  @override
  String get bosaiHeatOffSeason => '目前不在中暑警報的運作期間（每年 4 月下旬至 10 月下旬發布）';

  @override
  String bosaiHeatReportAt(int month, int day, String hour) {
    return '（$month/$day $hour 時發布）';
  }

  @override
  String get bosaiHeatTapHint => '點選後會顯示該都道府縣的攝影機列表。';

  @override
  String get bosaiHeatNone => '目前沒有發布中暑警報';

  @override
  String get bosaiHeatToday => '今天';

  @override
  String get bosaiHeatTomorrow => '明天';

  @override
  String bosaiHeatPrefCamerasTitle(String pref) {
    return '$pref的攝影機（中暑警報）';
  }

  @override
  String get bosaiWbgtCardTitle => '附近地點的暑熱壓力指數（WBGT）';

  @override
  String get bosaiWbgtUnavailable => '無法取得';

  @override
  String bosaiApproxDistance(String value) {
    return '約 $value';
  }

  @override
  String get bosaiWbgtNow => '現在';

  @override
  String get bosaiWbgtNoCurrent => '無實測值';

  @override
  String bosaiWbgtLevelAt(String level, String time) {
    return '$level（$time）';
  }

  @override
  String get bosaiWbgtForecast => '預測';

  @override
  String bosaiWbgtHour(int hour) {
    return '$hour 時';
  }

  @override
  String bosaiWbgtNextDayHour(int hour) {
    return '隔天 $hour 時';
  }

  @override
  String bosaiWbgtDateHour(int month, int day, int hour) {
    return '$month/$day $hour 時';
  }

  @override
  String get bosaiQuakeMuniNote =>
      '來源：氣象廳 地震資訊（依震度由大到小）。點選後會顯示該市區町村的攝影機列表。沒有攝影機的市區町村，將顯示震源周邊的攝影機。';

  @override
  String get bosaiEpicenterNearby => '震源周邊的攝影機（依距離排序）';

  @override
  String bosaiMuniCodeFallback(String code) {
    return '市區町村 $code';
  }

  @override
  String bosaiPrefEpicenterFallback(String pref) {
    return '$pref・顯示震源周邊的攝影機';
  }

  @override
  String bosaiMuniIntensityCamerasTitle(String name, String intensity) {
    return '$name的攝影機（震度$intensity）';
  }

  @override
  String bosaiLiveOnly(int count) {
    return '僅 LIVE（$count）';
  }

  @override
  String get bosaiMuniFallbackNote => '由於沒有對應此市區町村的攝影機，因此顯示該都道府縣內的所有攝影機';

  @override
  String get bosaiPrefNoCameras => '此都道府縣沒有攝影機';

  @override
  String get bosaiNoLiveCameras => '沒有 LIVE 直播的攝影機';

  @override
  String get bosaiNoCamerasWithin50km => '50 公里以內沒有攝影機';

  @override
  String get tipTitle => '支持開發者';

  @override
  String get tipIntro =>
      '本應用程式由個人開發與營運。您的支持將用於攝影機的調查與新增、監控伺服器的維護、氣象資料的對應等，也是持續更新的動力。支持完全出於自願。功能沒有差異，只是作為答謝，在一段時間內不顯示廣告。';

  @override
  String get tipCoffeeTitle => '用罐裝咖啡休息一下';

  @override
  String get tipCoffeeSubtitle => '請開發者喝一罐開發空檔的咖啡';

  @override
  String get tipSweetsTitle => '用甜點補充糖分';

  @override
  String get tipSweetsSubtitle => '支持專注寫程式所需的甜點與咖啡廳費用';

  @override
  String get tipLunchTitle => '用午餐為開發加油';

  @override
  String get tipLunchSubtitle => '請開發者吃一頓營養滿分的午餐，迎接下一個新功能';

  @override
  String get tipDevToolsTitle => '支持開發工具的費用';

  @override
  String get tipDevToolsSubtitle => '支持攝影機調查與伺服器監控所使用的服務費用';

  @override
  String get tipPreparing => '支持選項準備中，請稍後再試。';

  @override
  String get tipUnavailable => '此裝置無法使用應用程式內購買。';

  @override
  String get tipPurchaseStartFailed => '無法開始購買';

  @override
  String get tipThanks => '感謝您的支持！這是開發的最大動力。';

  @override
  String tipPurchaseFailed(String error) {
    return '無法完成購買（$error）';
  }

  @override
  String get tipAdFreeTitle => '對您支持的答謝';

  @override
  String get tipAdFreeIntro =>
      '您的支持是對開發者的鼓勵，並非購買去廣告功能。作為小小的答謝，在您支持之後的一段時間內，App 不會顯示廣告。';

  @override
  String tipAdFreeTier(int months, String perMonth) {
    return '答謝：$months個月不顯示廣告（每月$perMonth）';
  }

  @override
  String tipAdFreeActive(String date) {
    return '答謝的無廣告期間：至$date';
  }

  @override
  String tipAdFreeThanks(String date) {
    return '感謝您的支持！作為答謝，到$date為止不會顯示廣告。';
  }

  @override
  String get tipAdFreeNote => '答謝期間僅保存在本裝置中，重新安裝或更換手機時不會繼承。期間內再次支持時，會累加到剩餘期間。';

  @override
  String settingsSupportAdFree(String date) {
    return '答謝的無廣告期間：至$date';
  }

  @override
  String get tipUnknownError => '不明的錯誤';

  @override
  String get tipNoticeTitle => '購買前請確認';

  @override
  String tipNoticeBody(String store, String vendor) {
    return '支持將透過 $store 的應用程式內購買處理（退款依 $vendor 的規定辦理）。';
  }

  @override
  String get tipEula => 'EULA（Apple 標準使用許可協議）';

  @override
  String settingsDiagCrashRecords(int count, String name) {
    return '紀錄：$count 件\n最新：$name';
  }

  @override
  String get settingsDiagKindCrash => '當機';

  @override
  String get settingsDiagKindHang => '停止回應';

  @override
  String get settingsDiagKindCpu => 'CPU 異常';

  @override
  String get settingsDiagKindDiskWrite => '磁碟寫入異常';

  @override
  String settingsDiagCrashKinds(String kinds) {
    return '種類：$kinds';
  }

  @override
  String settingsDiagReadError(String error) {
    return '讀取錯誤：$error';
  }

  @override
  String get settingsDiagFetchFailed => '取得失敗';

  @override
  String get settingsDiagNotAcquired => '未取得(null)';

  @override
  String settingsDiagAcquired(String prefix) {
    return '已取得($prefix…)';
  }

  @override
  String settingsDiagError(String error) {
    return '錯誤：$error';
  }

  @override
  String get stockpileTitle => '防災儲備';

  @override
  String get stockpileEntryTitle => '防災儲備（物資清單）';

  @override
  String get stockpileEntrySubtitle => '依家庭人數計算所需數量並逐項確認';

  @override
  String get stockpileBosaiLink => '儲備夠了嗎？打開物資清單';

  @override
  String get stockpileHouseholdTitle => '家庭人數';

  @override
  String get stockpileAdults => '成人';

  @override
  String get stockpileChildren => '兒童';

  @override
  String get stockpileDaysLabel => '儲備天數';

  @override
  String stockpileDaysValue(int days) {
    return '$days天份';
  }

  @override
  String get stockpileSummaryTitle => '所需數量參考';

  @override
  String stockpileSummaryWater(int liters) {
    return '水 ${liters}L';
  }

  @override
  String stockpileSummaryMeals(int meals) {
    return '食物 $meals餐';
  }

  @override
  String get stockpileSummaryNote => '依據日本內閣府、農林水產省的參考標準（每人每天3L水、3餐）計算';

  @override
  String get stockpileSourceMaff => '農林水產省「家庭儲備入口網」';

  @override
  String get stockpileSourceCao => '內閣府「防災資訊網頁」';

  @override
  String stockpileProgress(int done, int total) {
    return '已完成 $done/$total';
  }

  @override
  String stockpileRequired(String quantity, String unit) {
    return '需要 $quantity$unit';
  }

  @override
  String get stockpileSearchButton => '查找';

  @override
  String get stockpileExpirySet => '登記保存期限';

  @override
  String stockpileExpiryOn(String date) {
    return '保存期限 $date';
  }

  @override
  String get stockpileExpirySoon => '即將到期';

  @override
  String get stockpileExpired => '已過期';

  @override
  String get stockpileExpiryClear => '清除保存期限';

  @override
  String get stockpileAddItem => '新增項目';

  @override
  String get stockpileItemNameLabel => '物品名稱';

  @override
  String get stockpileItemQuantityLabel => '需要數量';

  @override
  String get stockpileItemCategoryLabel => '分類';

  @override
  String get stockpileDeleteItem => '刪除項目';

  @override
  String get stockpileMarkPrepared => '已備妥';

  @override
  String get stockpileSectionExpiry => '保存期限';

  @override
  String get stockpileItemTapHint => '點選項目可登記保存期限、查看選購要點與購買連結';

  @override
  String get stockpileOfficialSite => '官方網站';

  @override
  String get stockpileInfants => '嬰幼兒（奶粉、尿布）';

  @override
  String stockpileNotifyExpiryBodyMany(String names, String date) {
    return '$names 即將到期（$date）';
  }

  @override
  String stockpileNotifyMoreItems(int count) {
    return '等$count項';
  }

  @override
  String get stockpileNotifyNameSeparator => '、';

  @override
  String stockpileDeleted(String item) {
    return '已刪除「$item」';
  }

  @override
  String get stockpileUndo => '復原';

  @override
  String get stockpileReset => '恢復初始狀態';

  @override
  String get stockpileResetConfirm => '將清除所有勾選、保存期限與新增的項目，恢復初始狀態。確定嗎？';

  @override
  String get stockpileSectionReminder => '提醒';

  @override
  String get stockpileExpiryReminder => '保存期限前1個月提醒';

  @override
  String get stockpileExpiryReminderSubtitle => '在所登記保存期限前1個月的上午9點，本機會發出通知';

  @override
  String get stockpileInspectionReminder => '檢查日提醒';

  @override
  String get stockpileInspectionReminderSubtitle => '3月11日與9月1日（防災日）上午9點通知';

  @override
  String get stockpileNotifyDenied => '未允許通知。請在系統「設定」中允許通知';

  @override
  String get stockpileNotifyTitle => '防災儲備檢查';

  @override
  String stockpileNotifyExpiryBody(String item, String date) {
    return '「$item」即將到期（$date）';
  }

  @override
  String get stockpileNotifyInspectionBody => '請檢查儲備物資的保存期限與數量';

  @override
  String get stockpileGuideWhy => '選購要點';

  @override
  String get stockpileGuideProducts => '可參考的產品';

  @override
  String get stockpileGuideProductsNote =>
      '點選可在合作商店搜尋該商品（行尾的 ↗ 為廠商官方頁面）。庫存與價格請在各商店確認。';

  @override
  String get stockpileGuideSearch => '尋找商品';

  @override
  String stockpileGuideSearchAt(String shop) {
    return '在$shop尋找';
  }

  @override
  String get stockpileGuideSources => '出處';

  @override
  String get stockpileDisclaimer => '所需數量為參考值，請依家庭情況調整';

  @override
  String get stockpileCatWaterFood => '水與食物';

  @override
  String get stockpileCatLightPower => '照明與電源';

  @override
  String get stockpileCatSanitation => '衛生';

  @override
  String get stockpileCatFirstAid => '急救與衛生用品';

  @override
  String get stockpileCatEvacuation => '避難用品';

  @override
  String get stockpileCatValuables => '貴重物品與資訊';

  @override
  String get stockpileUnitLiter => 'L';

  @override
  String get stockpileUnitMeal => '餐';

  @override
  String get stockpileUnitPiece => '個';

  @override
  String get stockpileUnitSheet => '張';

  @override
  String get stockpileUnitRoll => '卷';

  @override
  String get stockpileUnitPair => '雙';

  @override
  String get stockpileUnitPack => '包';

  @override
  String get stockpileUnitTimes => '次份';

  @override
  String get stockpileUnitDays => '天份';

  @override
  String get stockpileUnitSet => '套';

  @override
  String get stockpileItemWater => '長期保存水';

  @override
  String get stockpileItemStapleFood => '主食類應急食品';

  @override
  String get stockpileItemRetortFood => '軟罐頭食品';

  @override
  String get stockpileItemCannedFood => '罐頭';

  @override
  String get stockpileItemBabyFormula => '嬰兒奶粉、液態奶';

  @override
  String get stockpileItemFlashlight => '手電筒';

  @override
  String get stockpileItemBatteries => '乾電池';

  @override
  String get stockpileItemPowerBank => '行動電源';

  @override
  String get stockpileItemRadio => '攜帶式收音機';

  @override
  String get stockpileItemPortableToilet => '簡易廁所';

  @override
  String get stockpileItemToiletPaper => '衛生紙';

  @override
  String get stockpileItemWetWipes => '濕紙巾';

  @override
  String get stockpileItemGarbageBags => '垃圾袋';

  @override
  String get stockpileItemDiapers => '紙尿褲';

  @override
  String get stockpileItemFirstAidKit => '急救包';

  @override
  String get stockpileItemMedicine => '常備藥';

  @override
  String get stockpileItemMask => '口罩';

  @override
  String get stockpileItemDisinfectant => '消毒液';

  @override
  String get stockpileItemBackpack => '防災背包';

  @override
  String get stockpileItemBlanket => '鋁箔保溫毯';

  @override
  String get stockpileItemGloves => '工作手套';

  @override
  String get stockpileItemRope => '繩索';

  @override
  String get stockpileItemCash => '現金（含硬幣）';

  @override
  String get stockpileItemIdCopy => '身分證件影本';

  @override
  String get stockpileItemContactMemo => '聯絡方式備忘';

  @override
  String get stockpileItemCable => '充電線';

  @override
  String get stockpileChooseShop => '選擇商店';

  @override
  String get xAccountsTitle => '地方政府災害資訊（X）';

  @override
  String get xAccountsIntro =>
      '由都道府縣及國家機關營運的災害資訊帳號。官方性已於各機關網站確認。點選將開啟外部X。請務必確認營運主體的類別。';

  @override
  String get xAccountsBosaiLink => '查看地方政府災害資訊帳號（X）';

  @override
  String xAccountsDetailLink(String pref) {
    return '$pref的災害資訊帳號（X）';
  }

  @override
  String get xAccountsSectionPrefectures => '都道府縣';

  @override
  String get xAccountsSectionNational => '國家機關';

  @override
  String get xAccountsSectionMunicipalities => '市區町村';

  @override
  String get xAccountsSectionArea => '本地區';

  @override
  String get xAccountsSectionAll => '全部';

  @override
  String get xAccountsEmpty => '無法載入清單';

  @override
  String get xAccountsNotDedicated => '綜合帳號（非災害專用）';

  @override
  String get xAccountsTypeOfficial => '地方政府官方';

  @override
  String get xAccountsTypeGovRelated => '地方政府相關設施';

  @override
  String get xAccountsTypeNational => '國家機關（官方）';

  @override
  String get xAccountsTypeCompany => '民營企業';

  @override
  String get xAccountsTypeOrganization => '團體';

  @override
  String get xAccountsTypeIndividual => '個人';

  @override
  String get xAccountsTypeOtherArea => '其他地方政府';

  @override
  String get xAccountsTypeUnknown => '營運主體不明';

  @override
  String detailNotUpdatingSince(String date) {
    return '自$date起影像未更新';
  }

  @override
  String get mapLayerUnderpassTitle => '道路與地下道積水狀況';

  @override
  String get mapLayerUnderpassSubtitle =>
      '依感測器判定的可通行／注意／禁止通行（千葉市、埼玉市、柏市、平塚市、靜岡市、掛川市、靜岡縣、福井縣、兵庫縣、加古川市、高松市、佐世保市）';

  @override
  String mapLegendUnderpass(int n) {
    return '道路與地下道積水狀況（$n處）';
  }

  @override
  String mapLegendUnderpassSources(int n) {
    return '來自$n個地方政府的積水感測器資訊。開啟來源列表';
  }

  @override
  String get underpassLevel0 => '可通行';

  @override
  String get underpassLevel1 => '注意通行';

  @override
  String get underpassLevel2 => '禁止通行／積水';

  @override
  String get underpassLevelUnknown => '不明';

  @override
  String underpassUpdated(String at) {
    return '資訊來源更新: $at';
  }

  @override
  String get underpassOpenSource => '開啟資訊來源頁面';

  @override
  String get underpassNotice => '僅為感測器狀態顯示，並非影像。實際能否通行請依現場道路資訊板與交通管制。';

  @override
  String situationUnderpass(String source, String names, String label) {
    return '$source: $names$label';
  }

  @override
  String get mapLayerUnderpassNone => '沒有積水狀況資料';

  @override
  String get mapLayerRoadRegulationTitle => '道路通行管制（災害・氣象）';

  @override
  String get mapLayerRoadRegulationSubtitle =>
      '來自國土交通省道路資訊系統的禁止通行・管制（不含施工。國道・高速・部分縣道）';

  @override
  String mapLegendRoadRegulation(int n) {
    return '道路通行管制（$n件）';
  }

  @override
  String get roadRegulationLevel2 => '禁止通行';

  @override
  String get roadRegulationLevel1 => '車道・單側等管制';

  @override
  String roadRegulationSection(String section) {
    return '區間: $section';
  }

  @override
  String roadRegulationSince(String at) {
    return '管制開始: $at';
  }

  @override
  String get roadRegulationNotice =>
      '國土交通省道路資訊系統的管制資訊（不含施工管制）。最新情況請以現場標示與交通資訊為準。';

  @override
  String get roadRegulationOpenSource => '開啟道路資訊系統';

  @override
  String get mapLayerRoadRegulationNone => '沒有通行管制資料';

  @override
  String get mapLayerRoadClosuresTitle => '道路禁止通行・管制';

  @override
  String get mapLayerRoadClosuresSubtitle =>
      '依原因著色顯示（地方政府積水感測器＋國土交通省管制資訊，不含施工）';

  @override
  String mapLegendRoadClosures(int n) {
    return '道路禁止通行・管制（$n件）';
  }

  @override
  String get closureCauseFlood => '積水';

  @override
  String get closureCauseLandslide => '土石';

  @override
  String get closureCauseSnow => '雪';

  @override
  String get closureCauseWeather => '氣象';

  @override
  String get closureCauseOther => '其他';

  @override
  String get closureFilterAll => '全部';

  @override
  String get closureLegendNote => '實心＝禁止通行／空心＝管制・注意／小圓點＝感測器正常';

  @override
  String get closureClosed => '禁止通行';

  @override
  String get closureRestricted => '管制・注意';

  @override
  String get closureNormal => '可通行（感測器正常）';

  @override
  String get mapLayerRoadClosuresNone => '沒有資料';

  @override
  String get mapLayerTyphoonTitle => '颱風資訊';

  @override
  String get mapLayerTyphoonSubtitle => '路徑預報、預報圓、暴風警戒區';

  @override
  String get mapLayerTyphoonNone => '目前沒有發布中的颱風或熱帶性低氣壓';

  @override
  String get mapLegendTyphoonTrack => '路徑';

  @override
  String get mapLegendTyphoonForecast => '預報路徑';

  @override
  String get mapLegendTyphoonCircle => '颱風圈';

  @override
  String get mapLegendTyphoonStorm => '暴風範圍·暴風警戒範圍';

  @override
  String get mapLegendTyphoonGale => '強風範圍';

  @override
  String get mapTyphoonAll => '全部';

  @override
  String typhoonNameNumber(int n) {
    return '颱風第$n號';
  }

  @override
  String get typhoonNameTd => '熱帶低氣壓（預計將發展為颱風）';

  @override
  String typhoonIntensity(String intensity) {
    return '$intensity';
  }

  @override
  String get typhoonIntensityStrong => '強';

  @override
  String get typhoonIntensityVeryStrong => '非常強';

  @override
  String get typhoonIntensityViolent => '猛烈';

  @override
  String bosaiTyphoonNow(String location, String pressure, String wind) {
    return '$location附近 · 中心氣壓 ${pressure}hPa · 最大風速 ${wind}m/s';
  }

  @override
  String bosaiTyphoonMoving(String course, String speed, String time) {
    return '向$course移動 ${speed}km/h · $time時';
  }

  @override
  String get bosaiTyphoonShowMap => '在地圖上查看路徑';

  @override
  String get bosaiTyphoonCamerasNow => '目前位置周邊的攝影機';

  @override
  String bosaiTyphoonCamerasAt(int hours) {
    return '$hours小時後接近地區的攝影機';
  }

  @override
  String bosaiTyphoonCamerasTitle(String name, int hours) {
    return '$name $hours小時後周邊的攝影機';
  }

  @override
  String get bosaiNoCamerasNearby => '周邊沒有攝影機';

  @override
  String get bosaiFloodSectionTitle => '指定河川有洪水通知';

  @override
  String bosaiFloodLevel(int n) {
    return '級別$n';
  }

  @override
  String get bosaiFloodKindCaution => '氾濫注意通知';

  @override
  String get bosaiFloodKindWarning => '氾濫警戒通知';

  @override
  String get bosaiFloodKindDanger => '氾濫危險通知';

  @override
  String get bosaiFloodKindOccurred => '泛濫發生通知';

  @override
  String bosaiFloodIssuedAt(String time) {
    return '$time發布';
  }

  @override
  String bosaiRiverCamerasTitle(String river) {
    return '$river的攝影機';
  }

  @override
  String get bosaiRiverNoCameras => '此河川沒有登錄的攝影機';

  @override
  String bosaiRiverPrefCameras(String pref) {
    return '查看$pref的攝影機';
  }

  @override
  String get mapRouteTooltip => '沿途攝影機';

  @override
  String get mapRouteMenu => '沿途攝影機';

  @override
  String get routeSheetSubtitle => '輸入出發地與目的地，只顯示路線附近的攝影機';

  @override
  String get routeOrigin => '出發地（地址·地名）';

  @override
  String get routeDestination => '目的地（地址·地名）';

  @override
  String get routeUseCurrentLocation => '目前位置';

  @override
  String get routeWidthLabel => '距道路的距離';

  @override
  String get routeToHere => '到這裡的路線';

  @override
  String get routeSearch => '搜尋路線';

  @override
  String get routeNotAvailable => '目前無法搜尋路線';

  @override
  String routePlaceNotFound(String query) {
    return '找不到「$query」';
  }

  @override
  String get routeNotFound => '找不到路線';

  @override
  String routeBanner(int count, String km) {
    return '沿途 $count 個 · 約 $km km';
  }

  @override
  String get routeClear => '清除';

  @override
  String get routeListTitle => '沿途攝影機（從出發地起）';

  @override
  String routeAlongKm(String km) {
    return '距出發地 $km km';
  }

  @override
  String get routeNoCameras => '此路線附近沒有攝影機';

  @override
  String get routeDisclaimer => '路線僅供參考。駕駛時請勿操作。';

  @override
  String get mapLayerSnowDepthTitle => '積雪深度';

  @override
  String get mapLayerSnowDepthSubtitle => '氣象廳解析積雪深度（每小時·冬季）';

  @override
  String get mapLayerSnowfall24hTitle => '24小時降雪量';

  @override
  String get mapLayerSnowfall24hSubtitle => '氣象廳解析降雪量（過去24小時·冬季）';

  @override
  String mapLegendSnowDepth(String time) {
    return '積雪深度 $time（cm）';
  }

  @override
  String mapLegendSnowfall24h(String time) {
    return '24小時降雪量 $time（cm）';
  }

  @override
  String get situationTitle => '目前狀況';

  @override
  String situationCount(int n) {
    return '$n項';
  }

  @override
  String situationButtonLabel(int count) {
    return '$count項提醒';
  }

  @override
  String situationSpecial(String prefs) {
    return '特別警報: $prefs';
  }

  @override
  String situationDanger(String prefs) {
    return '危險警報（警戒級別4）: $prefs';
  }

  @override
  String situationTyphoon(String name, String location) {
    return '$name $location附近';
  }

  @override
  String situationFlood(String river, String kind) {
    return '洪水預報: $river $kind';
  }

  @override
  String situationQuake(String intensity, String place, String time) {
    return '地震 震度$intensity $place（$time）';
  }

  @override
  String situationMore(int n) {
    return '另有$n項';
  }

  @override
  String get situationSource => '來源：氣象廳 · 點選查看詳情';

  @override
  String routePickPlaceTitle(String query) {
    return '「$query」的候選';
  }

  @override
  String routeCandidateCamera(String name, String pref) {
    return '$name（攝影機·$pref）';
  }

  @override
  String get bosaiTabSnow => '積雪';

  @override
  String get bosaiSnowNone => '目前沒有觀測到積雪的地點';

  @override
  String get bosaiSnowUnavailable => '無法取得積雪觀測值';

  @override
  String bosaiSnowObservedAt(int month, int day, String hour, String minute) {
    return '（$month/$day $hour:$minute 觀測）';
  }

  @override
  String get bosaiSnowDisclaimer => '為AMeDAS及道路管理者觀測點的數值，可能與整個地區的積雪情況不同。';

  @override
  String get bosaiSnowTapHint => '點選都道府縣可查看各市區町村的觀測點。';

  @override
  String bosaiSnowPrefSummary(int cm, String station, int n) {
    return '最深 ${cm}cm（$station）・觀測點 $n處';
  }

  @override
  String bosaiSnowDepthCm(int cm) {
    return '積雪深度 ${cm}cm';
  }

  @override
  String bosaiSnow24hCm(int cm) {
    return '24小時降雪量 ${cm}cm';
  }

  @override
  String get bosaiSnowNearbyTitle => '附近觀測點的積雪';

  @override
  String get bosaiSnowNoSnowAtPoint => '無積雪';

  @override
  String get bosaiSnowNoData => '缺測';

  @override
  String get bosaiSnowMuniCameras => '查看該市區町村的攝影機';

  @override
  String bosaiSnowPrefCamerasTitle(String pref) {
    return '$pref的攝影機（積雪）';
  }

  @override
  String get mapLayerOldMapTitle => '舊地圖（今昔地圖）';

  @override
  String get mapLayerOldMapSubtitle => '將明治至平成時期的地形圖與現在比較（全國59個地區）';

  @override
  String mapLegendOldMap(String region, String era) {
    return '$region地形圖 $era';
  }

  @override
  String get mapOldMapNoRegion => '此處沒有舊地圖（請移動到有資料的地區）';

  @override
  String get mapOldMapCompareVertical => '左右比較';

  @override
  String get mapOldMapCompareHorizontal => '上下比較';

  @override
  String get mapOldMapCompareOpacity => '透明度比較';

  @override
  String get mapOldMapOldSide => '過去';

  @override
  String get mapOldMapNewSide => '現在';

  @override
  String mapOldMapEraRange(int start, int end) {
    return '$start〜$end年';
  }

  @override
  String mapOldMapEraSingle(int year) {
    return '$year年';
  }

  @override
  String get mapOldMapNoticeTitle => '關於舊地圖';

  @override
  String get mapOldMapNoticeBody =>
      '・將「今昔マップ on the web」的舊版地形圖疊在現在的地圖上。拖曳分界線上的把手即可比較新舊\n・舊地圖在部分地點可能有數十公尺以上的位置偏差\n・僅供了解過去曾是河流或海洋的地方。防災判斷請一併確認災害地圖及地方政府資訊';

  @override
  String get oldMapDisclaimer => '舊地圖可能有位置偏差。僅作為了解土地形成的參考';

  @override
  String get settingsKjmap => '今昔マップ on the web（舊地圖）';

  @override
  String get settingsKjmapNote => '時間序列地形圖瀏覽網站（(C)谷 謙二）。「舊地圖」圖層的來源';

  @override
  String get waterLevelTitle => '水位';

  @override
  String waterLevelStation(String name, int dist) {
    return '觀測站：$name（距攝影機約$dist公尺）';
  }

  @override
  String waterLevelLatest(String value, String time) {
    return '$value m（$time 現在）';
  }

  @override
  String get waterLevelLoading => '正在取得水位…';

  @override
  String get waterLevelNoData => '無法取得水位資料';

  @override
  String get waterLevelLast48h => '過去48小時的水位';

  @override
  String get waterLevelForecast => '預測';

  @override
  String get waterLevelRsrv => '水防團待命水位';

  @override
  String get waterLevelWarn => '氾濫注意水位';

  @override
  String get waterLevelSpcl => '避難判斷水位';

  @override
  String get waterLevelDng => '氾濫危險水位';

  @override
  String get waterLevelSource => '來源：國土交通省「河川防災資訊」';

  @override
  String get waterLevelOpenSite => '在河川防災資訊網站查看';

  @override
  String get waterLevelNote => '水位僅供參考。是否避難請依照當地政府的避難資訊。';

  @override
  String get waterLevelElevationNote => '此觀測站的水位以海拔高度（距海平面的高度）表示。';

  @override
  String get settingsDataSaver => '流量節省模式';

  @override
  String get settingsDataSaverSubtitle =>
      '停止圖像自動更新與列表縮圖，以減少流量。選擇「自動」時，會在裝置開啟省流量設定或您位於特別警報發布地區時啟用。';

  @override
  String get settingsDataSaverAuto => '自動';

  @override
  String get settingsDataSaverOn => '一律開啟';

  @override
  String get settingsDataSaverOff => '一律關閉';

  @override
  String get detailDataSaverChip => '流量節省中（自動更新已關閉）';

  @override
  String get detailDataSaverTapToPlay => '點按播放';

  @override
  String waveTitle(String area) {
    return '浪高預報（$area）';
  }

  @override
  String get waveDayToday => '今日';

  @override
  String get waveDayTomorrow => '明日';

  @override
  String get waveDayAfter => '後天';

  @override
  String waveMeters(String value) {
    return '$value公尺';
  }

  @override
  String waveUnder(String value) {
    return '未滿$value公尺';
  }

  @override
  String waveThen(String a, String b) {
    return '$a → $b';
  }

  @override
  String waveSometimes(String a, String b) {
    return '$a，時有$b';
  }

  @override
  String waveTemporarily(String a, String b) {
    return '$a，一時$b';
  }

  @override
  String waveSwell(String text) {
    return '$text（伴隨海浪）';
  }

  @override
  String waveException(String place, String text) {
    return '但$place：$text';
  }

  @override
  String waveRaw(String raw) {
    return '$raw（日文）';
  }

  @override
  String get waveSource => '來源：氣象廳「天氣預報」';

  @override
  String get waveNote => '出海前請確認最新的氣象與海況資訊，並依現場狀況自行判斷。';

  @override
  String waveTideTitle(String area) {
    return '海浪與潮位（$area）';
  }

  @override
  String get tideTitle => '潮位';

  @override
  String tideStation(String name, String km) {
    return '潮位：$name（距攝影機約 $km km）';
  }

  @override
  String tideNow(String value, String time) {
    return '目前 $value cm（$time）';
  }

  @override
  String get tideRising => '↑漲潮';

  @override
  String get tideFalling => '↓退潮';

  @override
  String tideHighToday(String list) {
    return '今日滿潮 $list';
  }

  @override
  String tideLowToday(String list) {
    return '今日乾潮 $list';
  }

  @override
  String tideItem(String time, String value) {
    return '$time $value cm';
  }

  @override
  String get tideAstroNote => '滿潮、乾潮的時刻與高度為天文潮位（預測值），實際會受天氣影響而變化。';

  @override
  String get tideDatum => '潮位為相對於東京灣平均海面（T.P.）的高度。';

  @override
  String get tideDerived => '滿潮、乾潮及漲退潮由本應用程式根據日本氣象廳的資料計算得出。';

  @override
  String get tideSource => '來源：氣象廳「潮位觀測資訊」';

  @override
  String get pwTitle => '此地點的天氣';

  @override
  String get pwSourceShort => '氣象廳';

  @override
  String pwObsTime(String time) {
    return '$time觀測';
  }

  @override
  String pwNearStation(String name, String km) {
    return '最近的觀測點 $name（$km公里）';
  }

  @override
  String pwWindNow(String dir, String v) {
    return '風 $dir ${v}m/s';
  }

  @override
  String pwPrecipNow(String v) {
    return '降雨量 ${v}mm/h';
  }

  @override
  String pwHumidityNow(String v) {
    return '濕度 $v%';
  }

  @override
  String get pwRowRain => '降水量';

  @override
  String get pwRowPop => '降水機率';

  @override
  String get pwCalm => '靜風';

  @override
  String get pwDir1 => '北北東';

  @override
  String get pwDir2 => '北東';

  @override
  String get pwDir3 => '東北東';

  @override
  String get pwDir4 => '東';

  @override
  String get pwDir5 => '東南東';

  @override
  String get pwDir6 => '南東';

  @override
  String get pwDir7 => '南南東';

  @override
  String get pwDir8 => '南';

  @override
  String get pwDir9 => '南南西';

  @override
  String get pwDir10 => '南西';

  @override
  String get pwDir11 => '西南西';

  @override
  String get pwDir12 => '西';

  @override
  String get pwDir13 => '西北西';

  @override
  String get pwDir14 => '北西';

  @override
  String get pwDir15 => '北北西';

  @override
  String get pwDir16 => '北';

  @override
  String pwRepTemp(String name) {
    return '氣溫為代表地點$name的預報';
  }

  @override
  String pwWeekNote(String area, String station) {
    return '一週預報為$area，氣溫為$station';
  }

  @override
  String pwWeekNoteArea(String area) {
    return '一週預報為$area';
  }

  @override
  String pwWeekNoteNear(String area, String near, String station) {
    return '一週預報為$area，氣溫今明兩天為$near，之後為$station';
  }

  @override
  String get pwSource =>
      '出處：氣象廳網站（天氣分布預報、區域時間序列預報、府縣天氣預報、AMeDAS）。天氣圖示：Meteocons（Bas Milius, MIT）';

  @override
  String pwIssued(String time) {
    return '$time發表';
  }

  @override
  String get pwWeekday1 => '週一';

  @override
  String get pwWeekday2 => '週二';

  @override
  String get pwWeekday3 => '週三';

  @override
  String get pwWeekday4 => '週四';

  @override
  String get pwWeekday5 => '週五';

  @override
  String get pwWeekday6 => '週六';

  @override
  String get pwWeekday7 => '週日';

  @override
  String pwHour(String h) {
    return '$h時';
  }

  @override
  String get pwLevel5 => '特別警報';

  @override
  String get pwLevel4 => '危險警報';

  @override
  String get pwLevel3 => '警報';

  @override
  String get pwLevel2 => '注意報';

  @override
  String pwWarnBadge(String name, String n) {
    return '$name (Lv.$n)';
  }

  @override
  String pwWarnSheetTitle(String city) {
    return '$city的警報和注意報';
  }

  @override
  String get pwWarnOpenTab => '在防災分頁查看';

  @override
  String get adRemoveLink => '支持開發者，移除廣告';

  @override
  String get detailSupportNote => '本應用程式由個人開發與營運。';

  @override
  String get stockpileIntroBody =>
      '發生大規模災害後，電力、自來水和物流可能中斷，救援物資可能需要數日才能送達。日本政府建議至少儲備3天、最好1週的用品。';

  @override
  String get stockpileIntroStep1 => '輸入家庭人數和天數，即可了解所需數量';

  @override
  String get stockpileIntroStep2 => '勾選家中已有的物品，即可了解還缺什麼';

  @override
  String get stockpileIntroStep3 => '登記保存期限後，到期前會提醒您';

  @override
  String get stockpileIntroCta => '請先從水和食品開始確認。';

  @override
  String get catalogLoading => '正在載入攝影機資訊…';

  @override
  String get catalogLoadFailed => '無法載入攝影機資訊。請檢查網路連線後再試一次。';

  @override
  String get tsunamiCamerasTitle => '海嘯預報區沿岸的攝影機';

  @override
  String get tsunamiCamerasNote => '以下是發布對象沿岸附近的攝影機。海中和海岸附近很危險。請勿靠近海岸和河川。';

  @override
  String get tsunamiAreaNoCameras => '此區域沿岸附近沒有攝影機';

  @override
  String get tsunamiNoTargets => '目前沒有對象區域';

  @override
  String get tsunamiKindMajor => '大海嘯警報';

  @override
  String get tsunamiKindWarning => '海嘯警報';

  @override
  String get tsunamiKindAdvisory => '海嘯注意警報';

  @override
  String get tsunamiKindForecast => '海嘯預報（略有海平面變化）';

  @override
  String tsunamiExpectedHeight(String height) {
    return '預計海嘯最大高度 $height';
  }

  @override
  String tsunamiHeightM(String h) {
    return '$h米';
  }

  @override
  String tsunamiHeightUnder(String h) {
    return '未滿$h米';
  }

  @override
  String tsunamiHeightOver(String h) {
    return '超過$h米';
  }

  @override
  String get tsunamiHeightHuge => '巨大';

  @override
  String get tsunamiHeightHigh => '高';

  @override
  String tsunamiFromCoast(String km) {
    return '距海岸 $km 公里';
  }

  @override
  String wvTitle(String area) {
    return '大家的天氣（$area）';
  }

  @override
  String wvNowCount(int n) {
    return '現在 $n人';
  }

  @override
  String wvMuniCount(String name, int n) {
    return '其中$name $n人';
  }

  @override
  String get wvEmpty => '還沒有投票。現在天氣如何？';

  @override
  String get wvNow => '現在';

  @override
  String get wvFailed => '投票傳送失敗';

  @override
  String wvVoteFor(String kind) {
    return '投票：$kind';
  }

  @override
  String get wvSun => '晴';

  @override
  String get wvCloud => '陰';

  @override
  String get wvRain => '雨';

  @override
  String get wvSnow => '雪';

  @override
  String get wvThunder => '雷';

  @override
  String get wvEmptyOther => '此區域還沒有投票';

  @override
  String wvHourCount(int h, int n) {
    return '$h點 $n人';
  }

  @override
  String get wvBackToHere => '目前位置';

  @override
  String wvNation(int n) {
    return '全國最近6小時 $n人';
  }
}
