"""check_special_warnings の判定と都道府県抽出をフェイクHTTPでテストする。"""

from unittest import mock

from tools import bosai_notify

R8_REPORTS = [
    {  # 東京: 大雨特別警報(33) 発表中
        "publishingOffice": "気象庁",
        "reportDatetime": "2026-08-20T10:00:00+09:00",
        "warning": {"class10Items": [
            {"areaCode": "130010",
             "kinds": [{"code": "33", "status": "発表"}]},
        ]},
    },
    {  # 同官署の古い報（無視されること）
        "publishingOffice": "気象庁",
        "reportDatetime": "2026-08-20T09:00:00+09:00",
        "warning": {"class10Items": [
            {"areaCode": "140010",
             "kinds": [{"code": "33", "status": "発表"}]},
        ]},
    },
    {  # 大阪管区: 高潮特別警報(38) は解除済み（除外されること）
        "publishingOffice": "大阪管区気象台",
        "reportDatetime": "2026-08-20T10:00:00+09:00",
        "warning": {"class10Items": [
            {"areaCode": "270000",
             "kinds": [{"code": "38", "status": "解除"}]},
        ]},
    },
]


def _fake_get(url, timeout=30):
    resp = mock.Mock(); resp.status_code = 200
    resp.json.return_value = R8_REPORTS
    return resp


def test_new_special_warning_carries_pref_code():
    with mock.patch.object(bosai_notify.requests, "get", _fake_get):
        events, current = bosai_notify.check_special_warnings(
            {"active_special": []})
    assert current == ["13:33"]
    assert events == [("13", "33", "special", "大雨特別警報")]


def test_danger_warning_uses_danger_family():
    reports = [{
        "publishingOffice": "横浜地方気象台",
        "reportDatetime": "2026-08-22T18:43:00+09:00",
        "warning": {"class10Items": [
            {"areaCode": "140010",
             "kinds": [{"code": "43", "status": "発表"}]},
        ]},
    }]
    resp = mock.Mock(); resp.status_code = 200; resp.json.return_value = reports
    with mock.patch.object(bosai_notify.requests, "get",
                           lambda url, timeout=30: resp):
        events, current = bosai_notify.check_special_warnings(
            {"active_special": []})
    assert current == ["14:43"]
    assert events == [("14", "43", "danger", "大雨危険警報")]


def test_aggregate_same_warning_multiple_prefs_into_one_national_push():
    events = [("13", "33", "special", "大雨特別警報"),
              ("14", "33", "special", "大雨特別警報"),
              ("12", "33", "special", "大雨特別警報")]
    pushes = bosai_notify.aggregate_warning_pushes(events)
    topics = [p[0] for p in pushes]
    # 全国1通 + 県別3通
    assert topics == ["special-warning", "special-warning-12",
                      "special-warning-13", "special-warning-14"]
    title, body = pushes[0][1], pushes[0][2]
    assert title == "大雨特別警報が発表されました"
    assert "千葉県・東京都・神奈川県" in body


def test_aggregate_mixed_warnings_summarized():
    events = [("13", "33", "special", "大雨特別警報"),
              ("14", "35", "special", "暴風特別警報")]
    pushes = bosai_notify.aggregate_warning_pushes(events)
    nat = pushes[0]
    assert nat[0] == "special-warning"
    assert nat[1] == "特別警報が発表されました"
    assert "東京都に大雨特別警報" in nat[2] and "神奈川県に暴風特別警報" in nat[2]


def test_aggregate_multiple_kinds_same_pref_merged():
    events = [("14", "33", "special", "大雨特別警報"),
              ("14", "35", "special", "暴風特別警報")]
    pushes = bosai_notify.aggregate_warning_pushes(events)
    pref_push = [p for p in pushes if p[0] == "special-warning-14"]
    assert len(pref_push) == 1
    assert "大雨特別警報・暴風特別警報" in pref_push[0][2]
    assert "ほか1件" in pref_push[0][1]


def test_aggregate_danger_prefs_do_not_mix_in_pref_topics():
    """同一チェックで福島=土砂災害危険警報・茨城=大雨危険警報が並んでも、
    県別トピックの本文に他県の警報が混ざらない（2026-09-07 の実発表パターン）"""
    events = [("07", "49", "danger", "土砂災害危険警報"),
              ("08", "43", "danger", "大雨危険警報")]
    pushes = {p[0]: (p[1], p[2]) for p in bosai_notify.aggregate_warning_pushes(events)}
    assert set(pushes) == {"danger-warning", "danger-warning-07", "danger-warning-08"}
    nat_title, nat_body = pushes["danger-warning"]
    assert nat_title == "危険警報が発表されました（警戒レベル4相当）"
    assert "福島県に土砂災害危険警報" in nat_body and "茨城県に大雨危険警報" in nat_body
    t07, b07 = pushes["danger-warning-07"]
    assert t07.startswith("土砂災害危険警報が発表されました")
    assert b07.startswith("福島県に土砂災害危険警報") and "大雨" not in b07 and "茨城" not in b07
    t08, b08 = pushes["danger-warning-08"]
    assert t08.startswith("大雨危険警報が発表されました")
    assert b08.startswith("茨城県に大雨危険警報") and "土砂" not in b08 and "福島" not in b08


def test_aggregate_danger_family_separate_topic_and_tag():
    events = [("14", "43", "danger", "大雨危険警報"),
              ("13", "33", "special", "大雨特別警報")]
    pushes = bosai_notify.aggregate_warning_pushes(events)
    topics = [p[0] for p in pushes]
    assert "special-warning" in topics and "danger-warning" in topics
    danger_nat = [p for p in pushes if p[0] == "danger-warning"][0]
    assert "レベル4" in danger_nat[1] and "神奈川県" in danger_nat[2]


def test_already_active_warning_not_renotified():
    with mock.patch.object(bosai_notify.requests, "get", _fake_get):
        events, current = bosai_notify.check_special_warnings(
            {"active_special": ["13:33"]})
    assert events == []
    assert current == ["13:33"]


def test_same_office_parallel_products_are_merged():
    # 実例(2026-08-23 石垣島): 同一官署・同時刻でも気象警報(VPWW55)と
    # 土砂災害(VPWW56)は別報。官署単位で1報に絞ると土砂災害49が落ちる
    reports = [
        {"publishingOffice": "石垣島地方気象台",
         "reportDatetime": "2026-08-23T07:06:00+09:00",
         "dataTypeCode": "VPWW55",
         "warning": {"class10Items": [
             {"areaCode": "474010",
              "kinds": [{"code": "03", "status": "危険警報から警報"}]},
         ]}},
        {"publishingOffice": "石垣島地方気象台",
         "reportDatetime": "2026-08-23T07:06:00+09:00",
         "dataTypeCode": "VPWW56",
         "warning": {"class10Items": [
             {"areaCode": "474010",
              "kinds": [{"code": "49", "status": "継続"}]},
         ]}},
    ]
    resp = mock.Mock(); resp.status_code = 200; resp.json.return_value = reports
    with mock.patch.object(bosai_notify.requests, "get",
                           lambda url, timeout=30: resp):
        events, current = bosai_notify.check_special_warnings(
            {"active_special": []})
    assert current == ["47:49"]
    assert events == [("47", "49", "danger", "土砂災害危険警報")]


def _quake_get(entries):
    resp = mock.Mock(); resp.status_code = 200
    resp.json.return_value = entries
    return lambda url, timeout=30: resp


def _recent_at():
    from datetime import datetime
    return datetime.now(bosai_notify.JST).replace(microsecond=0).isoformat()


def test_quake_multiple_reports_same_eid_send_single_push():
    # 実例(2026-08-23 茨城県南部): 同一eidが震度速報3報+詳報1報で並び、
    # 震度速報は anm/mag が空文字列。4通ではなく詳報ベースの1通にする
    at = _recent_at()
    entries = [
        {"eid": "20260823020005", "maxi": "5-", "anm": "", "mag": "",
         "at": at, "rdt": at},
        {"eid": "20260823020005", "maxi": "5-", "anm": "", "mag": "",
         "at": at, "rdt": at},
        {"eid": "20260823020005", "maxi": "5-", "anm": "茨城県南部",
         "mag": "5.9", "at": at, "rdt": at},
        {"eid": "20260823020005", "maxi": "5-", "anm": "", "mag": "",
         "at": at, "rdt": at},
    ]
    with mock.patch.object(bosai_notify.requests, "get", _quake_get(entries)):
        events = bosai_notify.check_quakes({"notified_quakes": []})
    assert len(events) == 1
    eid, title, body, topics = events[0]
    assert eid == "20260823020005"
    assert title == "震度5弱の地震が発生しました"
    assert body.startswith("茨城県南部で震度5弱（M5.9・")
    assert topics == ["quake5"]


def test_quake_sokuho_only_omits_empty_place_and_mag():
    # 震度速報しかない時点でも欠落文（「で震度」「M・」）にしない
    at = _recent_at()
    entries = [{"eid": "e1", "maxi": "5-", "anm": "", "mag": "",
                "at": at, "rdt": at}]
    with mock.patch.object(bosai_notify.requests, "get", _quake_get(entries)):
        events = bosai_notify.check_quakes({"notified_quakes": []})
    assert len(events) == 1
    body = events[0][2]
    assert body.startswith("震度5弱を観測（")
    assert "で震度" not in body and "（M・" not in body


def test_quake_uses_highest_intensity_among_reports():
    # 速報5弱→詳報5強のときは5強で通知し、対応トピックへ送る
    at = _recent_at()
    entries = [
        {"eid": "e2", "maxi": "5-", "anm": "", "mag": "", "at": at, "rdt": at},
        {"eid": "e2", "maxi": "5+", "anm": "千葉県北西部", "mag": "6.1",
         "at": at, "rdt": at},
    ]
    with mock.patch.object(bosai_notify.requests, "get", _quake_get(entries)):
        events = bosai_notify.check_quakes({"notified_quakes": []})
    assert len(events) == 1
    assert "震度5強" in events[0][1]
    assert events[0][3] == ["quake5", "quake5up"]


def test_quake_already_notified_eid_skipped():
    at = _recent_at()
    entries = [{"eid": "e3", "maxi": "5-", "anm": "宮城県沖", "mag": "5.5",
                "at": at, "rdt": at}]
    with mock.patch.object(bosai_notify.requests, "get", _quake_get(entries)):
        events = bosai_notify.check_quakes({"notified_quakes": ["e3"]})
    assert events == []


def test_non_json_response_is_skipped_without_crash():
    # 気象庁が一時的にHTMLエラー等を返しても落ちず、状態も変えない
    resp = mock.Mock(); resp.status_code = 200; resp.json.side_effect = ValueError("no json")
    with mock.patch.object(bosai_notify.requests, "get", lambda url, timeout=30: resp):
        assert bosai_notify.check_quakes({"notified_quakes": []}) == []
        events, current = bosai_notify.check_special_warnings({"active_special": ["13:33"]})
    assert events == [] and current == ["13:33"]


def test_http_error_is_skipped():
    resp = mock.Mock(); resp.status_code = 503
    with mock.patch.object(bosai_notify.requests, "get", lambda url, timeout=30: resp):
        assert bosai_notify.check_quakes({"notified_quakes": []}) == []


def test_parse_jma_time_always_returns_jst():
    from datetime import datetime, timezone
    # 通常表記（+09:00）
    assert bosai_notify.parse_jma_time("2026-08-30T05:12:00+09:00").hour == 5
    # UTC表記(Z)が来ても本文の時刻がJSTになる（そのまま使うと9時間ずれる）
    assert bosai_notify.parse_jma_time("2026-08-29T20:12:00Z").strftime(
        "%Y-%m-%d %H:%M") == "2026-08-30 05:12"
    # オフセット無し（naive）はJSTとみなす。awareと比較できること
    naive = bosai_notify.parse_jma_time("2026-08-30T05:12:00")
    assert naive.tzinfo is not None
    assert naive == datetime(2026, 8, 29, 20, 12, tzinfo=timezone.utc)
    # 壊れた値でも例外を投げない（通知処理全体を落とさない）
    assert bosai_notify.parse_jma_time("").year == 1970
    assert bosai_notify.parse_jma_time(None).year == 1970


def test_quake_body_time_is_jst_even_when_source_is_utc():
    # 気象庁の at が "Z" 表記で来ても本文は JST 表記のままであること
    from datetime import datetime, timedelta, timezone
    at_utc = (datetime.now(timezone.utc) - timedelta(minutes=30)).replace(
        microsecond=0)
    entries = [{"eid": "e-utc", "maxi": "5-", "anm": "日向灘", "mag": "6.1",
                "at": at_utc.strftime("%Y-%m-%dT%H:%M:%S") + "Z",
                "rdt": at_utc.isoformat()}]
    with mock.patch.object(bosai_notify.requests, "get", _quake_get(entries)):
        events = bosai_notify.check_quakes({"notified_quakes": []})
    assert len(events) == 1
    expected = at_utc.astimezone(bosai_notify.JST).strftime("%H:%M")
    assert f"{expected}頃" in events[0][2]


def test_quake_naive_timestamp_does_not_crash():
    # オフセットが欠けた at（naive）でも TypeError で全滅せず、JSTとして扱う
    from datetime import datetime, timedelta
    at = (datetime.now(bosai_notify.JST) - timedelta(minutes=10)).replace(
        microsecond=0).strftime("%Y-%m-%dT%H:%M:%S")
    entries = [{"eid": "e-naive", "maxi": "5+", "anm": "能登半島沖",
                "mag": "6.5", "at": at, "rdt": at}]
    with mock.patch.object(bosai_notify.requests, "get", _quake_get(entries)):
        events = bosai_notify.check_quakes({"notified_quakes": []})
    assert len(events) == 1 and at[11:16] + "頃" in events[0][2]


FLOOD_REPORTS = [
    {"riverCode": "R1", "riverName": "荒川", "reportDatetime": "2026-09-15T10:00:00Z",
     "infoType": "通常", "item": {"code": "40", "name": "氾濫危険情報"},
     "class20s": ["11100", "11201", "13101"]},
    {"riverCode": "R2", "riverName": "利根川", "reportDatetime": "2026-09-15T10:00:00Z",
     "infoType": "通常", "item": {"code": "52", "name": "氾濫発生情報"},
     "class20s": ["08201"]},
    {"riverCode": "R3", "riverName": "多摩川", "reportDatetime": "2026-09-15T10:00:00Z",
     "infoType": "通常", "item": {"code": "30", "name": "氾濫警戒情報"},
     "class20s": ["13101"]},
    {"riverCode": "R4", "riverName": "訓練川", "reportDatetime": "2026-09-15T10:00:00Z",
     "infoType": "訓練", "item": {"code": "50", "name": "氾濫発生情報"},
     "class20s": ["27100"]},
]


def _flood_get(url, timeout=30):
    resp = mock.Mock(); resp.status_code = 200
    resp.json.return_value = FLOOD_REPORTS
    return resp


def test_flood_forecast_danger_and_occurrence_become_level4_and_5_events():
    with mock.patch.object(bosai_notify.requests, "get", _flood_get):
        events, current = bosai_notify.check_flood_forecasts({"active_special": []})
    # 荒川=埼玉・東京の2県に氾濫危険(レベル4相当)、利根川=茨城に氾濫発生(レベル5相当)。
    # 氾濫警戒(レベル3)と訓練は対象外
    assert events == [
        ("08", "flood5", "special", "利根川の氾濫発生情報"),
        ("11", "flood4", "danger", "荒川の氾濫危険情報"),
        ("13", "flood4", "danger", "荒川の氾濫危険情報"),
    ]
    assert current == ["08:flood5:R2", "11:flood4:R1", "13:flood4:R1"]
    pushes = bosai_notify.aggregate_warning_pushes(events)
    topics = [p[0] for p in pushes]
    assert topics == ["special-warning", "special-warning-08",
                      "danger-warning", "danger-warning-11", "danger-warning-13"]
    assert pushes[1][2].startswith("茨城県に利根川の氾濫発生情報")
    assert pushes[3][1] == "荒川の氾濫危険情報が発表されました（警戒レベル4相当）"


def test_flood_forecast_already_active_not_renotified_and_failure_keeps_keys():
    state = {"active_special": ["11:flood4:R1", "13:43"]}
    with mock.patch.object(bosai_notify.requests, "get", _flood_get):
        events, current = bosai_notify.check_flood_forecasts(state)
    assert [e[0] for e in events] == ["08", "13"]  # 埼玉の荒川は通知済み
    assert "11:flood4:R1" in current
    # 取得失敗: 前回の洪水キーだけ保つ（気象警報のキーは対象外）
    def _fail(url, timeout=30):
        resp = mock.Mock(); resp.status_code = 503
        return resp
    with mock.patch.object(bosai_notify.requests, "get", _fail):
        events, current = bosai_notify.check_flood_forecasts(state)
    assert events == [] and current == ["11:flood4:R1"]



def test_flood_forecast_without_class20s_uses_office_code_prefecture():
    """2026-09-20 善福寺川（東京都）の実データ: class20s が無く officeCodes のみ"""
    real = [{"riverName": "善福寺川", "riverCode": "830304004900",
             "reportDatetime": "2026-09-20T21:50:00+09:00", "infoType": "発表",
             "item": {"name": "レベル４氾濫危険警報", "code": "40",
                      "condition": "レベル４氾濫危険警報（発表）",
                      "areas": [{"name": "善福寺川", "code": "830304004900"}]},
             "officeCodes": ["130000"]}]

    def get(url, timeout=30):
        return mock.Mock(status_code=200, json=lambda: real, text="[]")

    with mock.patch.object(bosai_notify.requests, "get", get):
        events, current = bosai_notify.check_flood_forecasts({"active_special": []})
    assert events == [("13", "flood4", "danger", "善福寺川の氾濫危険情報")]
    assert current == ["13:flood4:830304004900"]


def _warning_reports(kinds_by_area):
    return [{
        "publishingOffice": "新潟地方気象台",
        "reportDatetime": "2026-12-20T05:00:00+09:00",
        "warning": {"class10Items": [
            {"areaCode": area, "kinds": kinds}
            for area, kinds in kinds_by_area.items()
        ]},
    }]


def _check_with(reports, active):
    resp = mock.Mock(); resp.status_code = 200; resp.json.return_value = reports
    with mock.patch.object(bosai_notify.requests, "get",
                           lambda url, timeout=30: resp):
        return bosai_notify.check_special_warnings({"active_special": active})


def test_snow_warning_uses_snow_family():
    """大雪警報(06)・暴風雪警報(02) は snow 系統。注意報(12・13)は対象外"""
    reports = _warning_reports({
        "150010": [{"code": "06", "status": "発表"},
                   {"code": "12", "status": "発表"}],
        "010011": [{"code": "02", "status": "継続"},
                   {"code": "13", "status": "発表"}],
    })
    events, current = _check_with(reports, [])
    assert current == ["01:02", "15:06"]
    assert events == [("01", "02", "snow", "暴風雪警報"),
                      ("15", "06", "snow", "大雪警報")]
    pushes = dict((t, (ti, b))
                  for t, ti, b in bosai_notify.aggregate_warning_pushes(events))
    assert set(pushes) == {"snow-warning", "snow-warning-01", "snow-warning-15"}
    assert pushes["snow-warning-15"][0] == "大雪警報が発表されました"
    assert "新潟県に大雪警報" in pushes["snow-warning-15"][1]
    # 特別警報・危険警報のトピックには流さない
    assert not any(t.startswith(("special-", "danger-")) for t in pushes)


def test_snow_warning_not_renotified_while_active():
    reports = _warning_reports({"150010": [{"code": "06", "status": "継続"}]})
    events, current = _check_with(reports, ["15:06"])
    assert events == [] and current == ["15:06"]


def test_snow_warning_lowered_from_special_is_not_a_new_issue():
    """大雪特別警報から大雪警報への切り替えは、新規発表として通知しない"""
    reports = _warning_reports(
        {"150010": [{"code": "06", "status": "特別警報から警報"}]})
    events, current = _check_with(reports, ["15:36"])
    assert events == [] and current == ["15:06"]


def _muni_reports(kinds_by_area):
    return [{
        "publishingOffice": "新潟地方気象台",
        "dataTypeCode": "VPWW55",
        "reportDatetime": "2026-12-20T05:00:00+09:00",
        "warning": {"class10Items": [], "class20Items": [
            {"areaCode": area, "kinds": kinds}
            for area, kinds in kinds_by_area.items()
        ]},
    }]


def test_snow_municipality_events_and_pushes():
    reports = _muni_reports({
        "1522200": [{"code": "06", "status": "発表"},
                    {"code": "02", "status": "発表"},
                    {"code": "12", "status": "継続"}],
        "1510000": [{"status": "発表警報・注意報はなし"}],
        "1520200": [{"code": "06", "status": "継続"}],
        "1521000": [{"code": "06", "status": "特別警報から警報"}],
    })
    state = {"active_snow_muni": ["1520200:06"]}
    events, current = bosai_notify.check_snow_municipalities(state, reports)
    assert current == ["1520200:06", "1521000:06", "1522200:02", "1522200:06"]
    # 継続中と、特別警報からの切り替えは通知しない
    assert events == [("1522200", "02", "暴風雪警報"), ("1522200", "06", "大雪警報")]
    pushes = bosai_notify.municipality_pushes(events, {"1522200": "上越市"}, "t1")
    assert pushes == [("snow-warning-1522200",
                       "大雪警報・暴風雪警報が発表されました",
                       "新潟県上越市に大雪警報・暴風雪警報。周辺のライブカメラを確認できます",
                       "snow-15-t1")]
    # 名称が引けなくても送る
    assert bosai_notify.municipality_pushes(events, {})[0][2].startswith("新潟県に")


def test_snow_municipality_pushes_collapse_within_prefecture():
    """同じ県の通知は題名と collapse をそろえる（複数選んでいる人に1件で見せる）。
    本文は、そのトピックの市区町村が先頭"""
    names = {"1522200": "上越市", "1521700": "妙高市", "1521600": "糸魚川市",
             "1520200": "長岡市", "1520400": "三条市", "1521000": "十日町市",
             "0121400": "稚内市"}
    events = [(c, "06", "大雪警報") for c in names if c != "1521000"]
    events.append(("1521000", "02", "暴風雪警報"))
    pushes = {p[0]: p for p in
              bosai_notify.municipality_pushes(events, names, "202612200510")}
    assert len(pushes) == 7
    niigata = [p for t, p in pushes.items() if t.startswith("snow-warning-15")]
    assert {p[3] for p in niigata} == {"snow-15-202612200510"}
    assert {p[1] for p in niigata} == {"大雪警報・暴風雪警報が発表されました"}
    assert pushes["snow-warning-1522200"][2].startswith(
        "新潟県上越市・長岡市・三条市・十日町市 ほか2市町村に")
    assert pushes["snow-warning-1521700"][2].startswith("新潟県妙高市・")
    # 別の県は別の通知
    hokkaido = pushes["snow-warning-0121400"]
    assert hokkaido[3] == "snow-01-202612200510"
    assert hokkaido[1] == "大雪警報が発表されました"
    assert hokkaido[2].startswith("北海道稚内市に大雪警報")


def test_send_push_sets_collapse_fields():
    sent = {}

    def fake_post(url, headers=None, json=None, timeout=30):
        sent.update(json["message"])
        return mock.Mock()

    with mock.patch.object(bosai_notify.requests, "post", fake_post):
        bosai_notify.send_push("t", "p", "snow-warning-1522200", "題", "本文",
                               tab="warning", collapse="snow-15-x")
        assert sent["apns"]["headers"]["apns-collapse-id"] == "snow-15-x"
        assert sent["android"]["notification"]["tag"] == "snow-15-x"
        assert sent["android"]["notification"]["channel_id"] == "bosai"
        # 既存の通知には付けない
        bosai_notify.send_push("t", "p", "quake5", "題", "本文", tab="quake")
        assert "apns-collapse-id" not in sent["apns"]["headers"]
        assert "tag" not in sent["android"]["notification"]


def test_snow_municipality_first_run_only_remembers():
    """state に項目が無い初回は、発表中を覚えるだけ（導入時の一斉通知を防ぐ）"""
    reports = _muni_reports({"1522200": [{"code": "06", "status": "発表"}]})
    events, current = bosai_notify.check_snow_municipalities({}, reports)
    assert events == [] and current == ["1522200:06"]


def test_snow_municipality_fetch_failure_keeps_state():
    events, current = bosai_notify.check_snow_municipalities(
        {"active_snow_muni": ["1522200:06"]}, None)
    assert events == [] and current is None


def test_snow_report_stamps_use_report_time():
    """collapse の識別子は警報の発表時刻。同じ発表を 2 回送っても同じ値になる"""
    reports = _muni_reports({
        "3220100": [{"code": "06", "status": "発表"}],
        "3120100": [{"code": "10", "status": "発表"}],  # 雪の警報ではない
    })
    for rep in reports:
        rep["reportDatetime"] = "2026-12-26T07:38:00+09:00"
    stamps = bosai_notify.snow_report_stamps(reports)
    assert stamps == {"32": "202612260738"}
    events = [("3220100", "06", "大雪警報")]
    first = bosai_notify.municipality_pushes(events, {}, stamps)
    again = bosai_notify.municipality_pushes(
        events, {}, bosai_notify.snow_report_stamps(reports))
    assert first[0][3] == again[0][3] == "snow-32-202612260738"
    assert bosai_notify.snow_report_stamps(None) == {}


def test_content_collapse_same_for_resend():
    """同じ宛先・同じ文面なら同じ目印（2 回送っても 1 件に置き換わる）。違えば別"""
    a = bosai_notify.content_collapse("snow-warning-32", "大雪警報が発表されました", "島根県に大雪警報")
    assert a == bosai_notify.content_collapse(
        "snow-warning-32", "大雪警報が発表されました", "島根県に大雪警報")
    assert a != bosai_notify.content_collapse(
        "snow-warning", "大雪警報が発表されました", "島根県に大雪警報")
    assert a != bosai_notify.content_collapse(
        "snow-warning-32", "大雪警報が発表されました", "島根県に暴風雪警報")
    assert len(a.encode()) <= 64  # apns-collapse-id の上限
