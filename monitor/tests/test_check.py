"""check_camera の判定ロジックをフェイクHTTPでテストする。"""

from pathlib import Path

from monitor.check import check_camera

FIXTURES = Path(__file__).resolve().parent.parent.parent / "crawler" / "tests" / "fixtures"
PLACEHOLDER = (FIXTURES / "kawabou_placeholder.png").read_bytes()


class FakeResponse:
    def __init__(self, status=200, content=b"", headers=None):
        self.status_code = status
        self.content = content
        self.headers = headers or {}
        self.text = content.decode("utf-8", errors="replace")


class FakeSession:
    """呼び出しごとに responses から順に返す。"""

    def __init__(self, responses):
        self.responses = list(responses)
        self.requests = []

    def get(self, url, headers=None, timeout=None):
        self.requests.append({"url": url, "headers": headers or {}})
        return self.responses.pop(0)


def _camera(url="https://cam.example.jp/1.jpg"):
    return {
        "id": "test-1", "lat": 35.68, "lng": 139.75,
        "feed": {"type": "still_image", "url": url, "headers": {}, "requires_referer": False},
        "source": {"page_url": "https://example.jp/"},
    }


def test_placeholder_with_etag_keeps_failing():
    """プレースホルダ画像(200+ETag)が304で ok にすり抜けないこと。"""
    ph = FakeResponse(200, PLACEHOLDER, {"Content-Type": "image/png", "ETag": '"abc"'})
    state: dict = {}
    r1 = check_camera(FakeSession([ph]), _camera(), state)
    assert r1["state"] == "unknown" and r1["consecutive_failures"] == 1
    # 失敗時にETagを保存していないので、次回も条件なしで再取得され再び検知される
    r2 = check_camera(FakeSession([ph]), _camera(), state)
    r3 = check_camera(FakeSession([ph]), _camera(), state)
    assert r3["state"] == "error" and r3["consecutive_failures"] == 3


def test_ok_image_then_304_stays_ok():
    img = FakeResponse(200, b"\xff\xd8" + b"x" * 6000, {"Content-Type": "image/jpeg", "ETag": '"v1"'})
    state: dict = {}
    check_camera(FakeSession([img]), _camera(), state)      # dhash64はJPEGデコード失敗→hash None でも ok 扱い
    s = FakeSession([FakeResponse(304)])
    r2 = check_camera(s, _camera(), state)
    assert r2["state"] == "ok"
    assert s.requests[0]["headers"].get("If-None-Match") == '"v1"'


def test_http_error_counts_to_error():
    state: dict = {}
    for expected_state, n in [("unknown", 1), ("unknown", 2), ("error", 3)]:
        r = check_camera(FakeSession([FakeResponse(404), FakeResponse(404)]), _camera(), state)
        assert r["state"] == expected_state and r["consecutive_failures"] == n


def test_non_image_content_fails():
    html = FakeResponse(200, b"<html>maintenance</html>", {"Content-Type": "text/html"})
    state: dict = {}
    r = check_camera(FakeSession([html]), _camera(), state)
    assert r["state"] == "unknown" and r["consecutive_failures"] == 1


def test_empty_image_body_fails():
    # 実例(2026-08-29 石川県道路カメラ 中能登町金丸): HTTP 200・image/jpeg だが
    # Content-Length 0。カメラ停止中にサーバが空ファイルを配信する
    empty = FakeResponse(200, b"", {"Content-Type": "image/jpeg", "Last-Modified": "Sat, 29 Aug 2026 07:12:01 GMT"})
    state: dict = {}
    r = check_camera(FakeSession([empty]), _camera(), state)
    assert r["state"] == "unknown" and r["consecutive_failures"] == 1
    assert "last_modified" not in state


def test_stale_last_modified_is_frozen_immediately():
    # 実例(2026-08-29 スノーパークイエティ): 営業期間外で3月末の画像が配信され続ける。
    # 履歴が溜まるのを待たず Last-Modified が7日以上前なら frozen
    img = (FIXTURES / "kawabou_placeholder.png").read_bytes()  # デコード可能な画像なら何でもよい
    stale = FakeResponse(200, b"\xff\xd8" + img, {"Content-Type": "image/jpeg",
                                                   "Last-Modified": "Tue, 31 Mar 2026 15:57:14 GMT"})
    from datetime import datetime, timezone
    state: dict = {}
    r = check_camera(FakeSession([stale]), _camera(), state, now=datetime(2026, 4, 20, tzinfo=timezone.utc))
    assert r["state"] == "frozen"
    assert r["frozen_since"].startswith("2026-03-31")
    # 30日を過ぎると error（アプリで非表示）
    r = check_camera(FakeSession([stale]), _camera(), {}, now=datetime(2026, 10, 17, tzinfo=timezone.utc))
    assert r["state"] == "error" and r["frozen_since"].startswith("2026-03-31")


def test_recent_last_modified_stays_ok():
    from datetime import datetime, timezone
    from email.utils import format_datetime
    fresh = FakeResponse(200, b"\xff\xd8" + b"x" * 6000, {"Content-Type": "image/jpeg",
                                                       "Last-Modified": format_datetime(datetime.now(timezone.utc))})
    state: dict = {}
    r = check_camera(FakeSession([fresh]), _camera(), state)
    assert r["state"] == "ok"


def _yt_camera(ftype="youtube_video", url="abc123DEF45"):
    return {
        "id": "yt-1", "lat": 35.0, "lng": 139.0,
        "feed": {"type": ftype, "url": url, "headers": {}, "requires_referer": False},
        "source": {"page_url": "https://example.jp/"},
    }


def test_youtube_video_uses_oembed_and_ok_on_200():
    s = FakeSession([FakeResponse(200, b'{"title":"x"}'),
                     FakeResponse(200, b'<html>shell</html>')])
    r = check_camera(s, _yt_camera(), {})
    assert r["state"] == "ok"
    req = s.requests[0]["url"]
    assert req.startswith("https://www.youtube.com/oembed?url=")
    assert "abc123DEF45" in req


def test_youtube_video_dead_becomes_error_after_3():
    """削除/非公開IDは oEmbed が 403/404 → 3回連続で error（アプリ側で非表示）。"""
    state: dict = {}
    for expected, n in [("unknown", 1), ("unknown", 2), ("error", 3)]:
        r = check_camera(FakeSession([FakeResponse(403), FakeResponse(403)]), _yt_camera(), state)
        assert r["state"] == expected and r["consecutive_failures"] == n


def test_youtube_channel_checks_live_url():
    s = FakeSession([FakeResponse(200, b"<html>live</html>")])
    r = check_camera(s, _yt_camera("youtube_channel", "UCxxChannelIdxx"), {})
    assert r["state"] == "ok"
    assert s.requests[0]["url"] == "https://www.youtube.com/channel/UCxxChannelIdxx/live"


def test_youtube_channel_gone_fails():
    r = check_camera(FakeSession([FakeResponse(404), FakeResponse(404)]),
                     _yt_camera("youtube_channel", "UCxxChannelIdxx"), {})
    assert r["state"] == "unknown" and r["consecutive_failures"] == 1


def test_youtube_playlist_uses_playlist_oembed():
    s = FakeSession([FakeResponse(200, b'{"title":"pl"}')])
    r = check_camera(s, _yt_camera("youtube_video", "videoseries?list=PLxxYYzz"), {})
    assert r["state"] == "ok"
    assert "playlist%3Flist%3DPLxxYYzz" in s.requests[0]["url"]


def test_youtube_video_not_live_fails():
    """48時間より前に始まった配信のアーカイブは死とみなす。"""
    oembed = FakeResponse(200, b'{"title":"x"}')
    watch = FakeResponse(
        200, b'ytInitialPlayerResponse {"isLiveNow":false,'
             b'"startTimestamp":"2020-01-01T00:00:00+00:00"}')
    r = check_camera(FakeSession([oembed, watch]), _yt_camera(), {})
    assert r["state"] == "unknown" and r["consecutive_failures"] == 1


def test_youtube_video_unplayable_fails():
    oembed = FakeResponse(200, b'{"title":"x"}')
    watch = FakeResponse(
        200, b'ytInitialPlayerResponse "status":"UNPLAYABLE"')
    r = check_camera(FakeSession([oembed, watch]), _yt_camera(), {})
    assert r["state"] == "unknown"


def test_youtube_video_nightly_pause_stays_ok():
    """開始が直近(48h以内)の終了済み配信は夜間停止型として生存扱い。"""
    from datetime import datetime, timedelta, timezone
    recent = (datetime.now(timezone.utc) - timedelta(hours=5)).isoformat()
    oembed = FakeResponse(200, b'{"title":"x"}')
    watch = FakeResponse(
        200, ('ytInitialPlayerResponse {"isLiveNow":false,'
              '"startTimestamp":"%s"}' % recent).encode())
    r = check_camera(FakeSession([oembed, watch]), _yt_camera(), {})
    assert r["state"] == "ok"


def test_youtube_video_stale_waiting_fails_after_48h():
    """予定時刻を大きく過ぎた待機枠は、待機画面を 48 時間見続けたら失敗として数える（富良野）。"""
    from datetime import datetime, timedelta, timezone
    # 待機画面でも視聴者数の欄に "isLive":true が入る（実物のページで確認）
    page = (b'ytInitialPlayerResponse {"status":"LIVE_STREAM_OFFLINE","offlineSlate":'
            b'{"liveStreamOfflineSlateRenderer":{"scheduledStartTime":"1682577600"}},'
            b'"isUpcoming":true,"isLiveNow":false,"isLive":true}')
    oembed = FakeResponse(200, b'{"html":"<iframe>"}')
    t0 = datetime(2026, 11, 28, tzinfo=timezone.utc)
    state: dict = {}
    r = check_camera(FakeSession([oembed, FakeResponse(200, page)]), _yt_camera(), state, now=t0)
    assert r["state"] == "ok" and state["yt_waiting_since"] == t0.isoformat()
    r = check_camera(FakeSession([oembed, FakeResponse(200, page)]), _yt_camera(), state,
                     now=t0 + timedelta(hours=47))
    assert r["state"] == "ok"
    r = check_camera(FakeSession([oembed, FakeResponse(200, page)]), _yt_camera(), state,
                     now=t0 + timedelta(hours=48))
    assert r["state"] == "unknown" and r["consecutive_failures"] == 1
    # 配信が戻れば数え直す
    live = FakeResponse(200, b'ytInitialPlayerResponse "isLiveNow":true,"isLive":true')
    r = check_camera(FakeSession([oembed, live]), _yt_camera(), state, now=t0 + timedelta(hours=53))
    assert r["state"] == "ok" and "yt_waiting_since" not in state


def test_youtube_video_future_waiting_stays_ok():
    """これから始まる予定枠は従来どおり生存扱い。"""
    from datetime import datetime, timedelta, timezone
    now = datetime(2026, 11, 28, tzinfo=timezone.utc)
    sched = int((now + timedelta(hours=3)).timestamp())
    page = ('ytInitialPlayerResponse {"liveStreamOfflineSlateRenderer":{"scheduledStartTime":"%d"},'
            '"isUpcoming":true}' % sched).encode()
    state: dict = {}
    r = check_camera(FakeSession([FakeResponse(200, b'{"title":"x"}'), FakeResponse(200, page)]),
                     _yt_camera(), state, now=now)
    assert r["state"] == "ok" and "yt_waiting_since" not in state


def test_youtube_video_live_ok():
    oembed = FakeResponse(200, b'{"title":"x"}')
    watch = FakeResponse(200, b'ytInitialPlayerResponse "isLiveNow":true')
    r = check_camera(FakeSession([oembed, watch]), _yt_camera(), {})
    assert r["state"] == "ok"


def test_youtube_video_shell_response_keeps_ok():
    """同意画面等で判定材料がない場合、初回（state が空）だけは oEmbed 結果を採用（新規カメラを隠さない）。"""
    oembed = FakeResponse(200, b'{"title":"x"}')
    shell = FakeResponse(200, b'<html>consent</html>')
    r = check_camera(FakeSession([oembed, shell]), _yt_camera(), {})
    assert r["state"] == "ok"


def test_youtube_video_shell_response_holds_once_judged():
    """一度でも判定したカメラは、判定材料の無い回に oEmbed 200 で ok にしない（前回を保つ）。

    2026-10-14 シドニー オジロワシ・オレンジ ハヤブサ: 配信終了後に watch ページが一度も
    読めず、失敗歴が無いため ok のまま地図に残っていた
    """
    oembed = FakeResponse(200, b'{"title":"x"}')
    shell = FakeResponse(200, b'<html>consent</html>')
    state = {"consecutive_failures": 0, "last_ok_at": "2026-10-01T00:00:00+00:00"}
    r = check_camera(FakeSession([oembed, shell]), _yt_camera(), state)
    assert r["state"] == "unknown" and r["consecutive_failures"] == 0
    assert r["last_ok_at"] == "2026-10-01T00:00:00+00:00"


def test_youtube_video_shell_response_keeps_previous_failure():
    """配信終了と判定済みのカメラは、判定材料のない回に oEmbed 200 で正常へ戻さない。

    2026-10-03 釜山 海雲台: GitHub Actions で watch ページが取れない回が混ざり、
    9/23 に終わった枠が error⇄ok を往復して地図に出続けていた
    """
    oembed = FakeResponse(200, b'{"title":"x"}')
    shell = FakeResponse(429, b'<html>too many</html>')
    state = {"consecutive_failures": 5, "last_ok_at": "2026-09-23T00:00:00+00:00"}
    r = check_camera(FakeSession([oembed, shell]), _yt_camera(), state)
    assert r["state"] == "error"
    assert r["consecutive_failures"] == 5
    assert r["last_ok_at"] == "2026-09-23T00:00:00+00:00"


def test_yamaguchi_kasen_uses_resolved_image():
    """都度解決型 yamaguchi_kasen: main.py が解決した URL を取得し image_url/image_time を返す。"""
    from crawler.sources.yamaguchi_kasen import resolve_image_urls
    html = (FIXTURES / "yamaguchi_kasen_list.html").read_text(encoding="utf-8")
    url, at = resolve_image_urls(html)["001"]
    cam = _camera()
    cam["feed"] = {"type": "yamaguchi_kasen",
                   "url": "https://y-bousai.pref.yamaguchi.lg.jp/citizen/camera/krc_camera_list.aspx",
                   "camera_ref": "001", "headers": {}, "requires_referer": False}
    cam["_resolved_image"] = {"url": url, "time": at}
    s = FakeSession([FakeResponse(200, b"\xff\xd8" + b"x" * 6000, {"Content-Type": "image/jpeg"})])
    r = check_camera(s, cam, {})
    assert s.requests[0]["url"] == url
    assert r["state"] == "ok" and r["image_url"] == url and r["image_time"] == at
    # 未解決なら失敗として数える
    cam.pop("_resolved_image")
    r2 = check_camera(FakeSession([]), cam, {})
    assert r2["state"] == "unknown" and r2["consecutive_failures"] == 1


def test_shimane_suibo_uses_resolved_image():
    """都度解決型 shimane_suibo: main.py が解決した URL を取得し image_url/image_time を返す。"""
    from crawler.sources.shimane_suibo import resolve_image_urls
    text = (FIXTURES / "shimane_suibo_camera.json").read_text(encoding="utf-8")
    url, at = resolve_image_urls(text)["8193_90_1"]
    cam = _camera()
    cam["feed"] = {"type": "shimane_suibo",
                   "url": "https://www.suibou-shimane.jp/dyn/camera/camera.json",
                   "camera_ref": "8193_90_1", "headers": {}, "requires_referer": False}
    cam["_resolved_image"] = {"url": url, "time": at}
    s = FakeSession([FakeResponse(200, b"\xff\xd8" + b"x" * 6000, {"Content-Type": "image/jpeg"})])
    r = check_camera(s, cam, {})
    assert s.requests[0]["url"] == url
    assert r["state"] == "ok" and r["image_url"] == url and r["image_time"] == at
    cam.pop("_resolved_image")
    r2 = check_camera(FakeSession([]), cam, {})
    assert r2["state"] == "unknown" and r2["consecutive_failures"] == 1


def test_low_freq_hosts_are_skipped_outside_window():
    # 川の防災情報は「定期的なデータ収集はお控えください」と明記されているため、
    # 1日4回(UTC 18/0/6/12時台)の枠でのみ確認する
    from datetime import datetime, timezone

    from monitor.main import _skip_low_freq

    cam = {"feed": {"url": "https://cam.river.go.jp/cam/now/104353114.jpg"},
           "source": {"page_url": "https://www.river.go.jp/kawabou/pc/tm?scamId=1"}}
    other = {"feed": {"url": "https://example.jp/a.jpg"}, "source": {}}
    at = lambda h: datetime(2026, 8, 31, h, 30, tzinfo=timezone.utc)
    assert _skip_low_freq(cam, at(6)) is False      # 枠内 → 確認する
    assert _skip_low_freq(cam, at(0)) is False
    assert _skip_low_freq(cam, at(7)) is True       # 枠外 → 飛ばす
    assert _skip_low_freq(other, at(7)) is False    # 対象外ホストは常に確認


def test_resolve_youtube_channel_live():
    from monitor.check import resolve_youtube_channel_live
    live = ('<html><head><link rel="canonical" '
            'href="https://www.youtube.com/watch?v=WHC1TlIwQBw"></head></html>')
    idle = ('<html><head><link rel="canonical" '
            'href="https://www.youtube.com/channel/UCtM-h7mwQraxaT7-WIWC_lw"></head></html>')
    # canonical だけでは採用しない（再生可の印が要る）
    assert resolve_youtube_channel_live(live) is None
    assert resolve_youtube_channel_live(live + '"status":"OK"') == "WHC1TlIwQBw"
    # 2024年の予定枠のまま放置されたチャンネル（足寄町）: LIVE_STREAM_OFFLINE + isUpcoming
    assert resolve_youtube_channel_live(live + '"status":"LIVE_STREAM_OFFLINE","isUpcoming":true') is None
    assert resolve_youtube_channel_live(idle + '"status":"OK"') is None


def test_find_live_in_streams():
    from monitor.check import find_live_in_streams
    page = ('{"lockupViewModel":{"badgeStyle":"THUMBNAIL_OVERLAY_BADGE_STYLE_DEFAULT","contentId":"AAAAAAAAAA1"}}'
            '{"lockupViewModel":{"badgeStyle":"THUMBNAIL_OVERLAY_BADGE_STYLE_LIVE","contentId":"BBBBBBBBBB2"}}'
            '{"lockupViewModel":{"contentId":"CCCCCCCCCC3"}}')
    assert find_live_in_streams(page) == "BBBBBBBBBB2"
    assert find_live_in_streams(page.replace("_LIVE", "_DEFAULT")) is None


def test_pick_live_stream_prefers_camera_like_title():
    from monitor.check import pick_live_stream, list_live_in_streams
    page = ('{"lockupViewModel":{"badgeStyle":"THUMBNAIL_OVERLAY_BADGE_STYLE_LIVE","title":{"content":"【獣医師ライブ】キャリーに入らない猫"},"contentId":"AAAAAAAAAA1"}}'
            '{"lockupViewModel":{"badgeStyle":"THUMBNAIL_OVERLAY_BADGE_STYLE_LIVE","title":{"content":"【24時間配信】保護猫ルーム｜富士見台どうぶつ病院"},"contentId":"BBBBBBBBBB2"}}'
            '{"lockupViewModel":{"title":{"content":"過去の配信"},"contentId":"CCCCCCCCCC3"}}')
    lives = list_live_in_streams(page)
    assert [v for v, _ in lives] == ["AAAAAAAAAA1", "BBBBBBBBBB2"]
    # 目印（24時間）とカメラ名の語で保護猫ルームを選ぶ
    assert pick_live_stream(lives, "保護猫ルーム（富士見台どうぶつ病院）", None) == "BBBBBBBBBB2"
    # 前回の枠がまだ配信中ならそれを維持
    assert pick_live_stream(lives, "保護猫ルーム（富士見台どうぶつ病院）", "AAAAAAAAAA1") == "AAAAAAAAAA1"
    assert pick_live_stream([], "x", None) is None


def test_check_page_youtube_watch_link_dead():
    """誘導型の watch リンクで配信枠が終わっていたら失敗として数える"""
    from datetime import datetime, timezone
    from monitor.check import _check_page

    class R:
        status_code = 200
        headers = {}
        def __init__(self, text): self.text = text

    class Sess:
        def __init__(self, text): self.t = text
        def get(self, *a, **k): return R(self.t)

    cam = {"id": "x", "feed": {"type": "web_page", "url": "https://www.youtube.com/watch?v=AAAAAAAAAAA"}}
    now = datetime(2026, 10, 1, tzinfo=timezone.utc)
    dead = 'var ytInitialPlayerResponse = {"playabilityStatus":{"status":"UNPLAYABLE"}};'
    live = 'var ytInitialPlayerResponse = {"playabilityStatus":{"status":"OK"},"isLiveNow":true};'
    st = {}
    assert _check_page(Sess(dead), cam, st, now, 2)["state"] == "error"
    assert _check_page(Sess(live), cam, {}, now, 0)["state"] == "ok"


def test_check_page_youtube_channel_live_link():
    """チャンネルのライブへの誘導型: 配信が無い（canonical がチャンネル）なら失敗、判定材料が無ければ前回を保つ

    2026-10-03 保護猫カフェキズナ: 最後の配信が2年前なのに HTTP 200 で正常扱いだった
    """
    from datetime import datetime, timezone
    from monitor.check import _check_page

    class R:
        status_code = 200
        headers = {}
        def __init__(self, text): self.text = text

    class Sess:
        def __init__(self, text): self.t = text
        def get(self, *a, **k): return R(self.t)

    url = "https://www.youtube.com/channel/UCML_lMEOqOL78bghrm_7APw/live"
    cam = {"id": "x", "feed": {"type": "web_page", "url": url}}
    now = datetime(2026, 10, 3, tzinfo=timezone.utc)
    offline = '<link rel="canonical" href="https://www.youtube.com/channel/UCML_lMEOqOL78bghrm_7APw">'
    live = ('<link rel="canonical" href="https://www.youtube.com/watch?v=AAAAAAAAAAA">'
            'var ytInitialPlayerResponse = {"playabilityStatus":{"status":"OK"}};')
    upcoming_stale = ('<link rel="canonical" href="https://www.youtube.com/watch?v=AAAAAAAAAAA">'
                      'var ytInitialPlayerResponse = {"playabilityStatus":{"status":"OK"},"isUpcoming":true};')
    shell = '<html>consent</html>'
    assert _check_page(Sess(offline), cam, {}, now, 2)["state"] == "error"
    assert _check_page(Sess(offline), cam, {}, now, 0)["state"] == "unknown"
    assert _check_page(Sess(live), cam, {}, now, 2)["state"] == "ok"
    assert _check_page(Sess(upcoming_stale), cam, {}, now, 2)["state"] == "error"
    held = _check_page(Sess(shell), cam, {}, now, 3)
    assert held["state"] == "error" and held["consecutive_failures"] == 3
    assert _check_page(Sess(shell), cam, {}, now, 0)["state"] == "ok"


def test_monitor_budget_skips_after_deadline(tmp_path, monkeypatch):
    """時間予算を過ぎたら新しい確認を始めず、前回の結果を保ったまま保存する"""
    import json
    import monitor.main as m
    cams = [{"id": f"c{i}", "review": {"status": "approved"},
             "feed": {"type": "still_image", "url": f"https://example.jp/{i}.jpg"},
             "source": {"page_url": "https://example.jp/"}} for i in range(3)]
    (tmp_path / "cameras.json").write_text(json.dumps({"cameras": cams}), encoding="utf-8")
    (tmp_path / "status.json").write_text(json.dumps({"statuses": {"c0": {"state": "ok", "prev": True}}}), encoding="utf-8")
    monkeypatch.setattr(m, "CAMERAS_PATH", tmp_path / "cameras.json")
    monkeypatch.setattr(m, "STATUS_PATH", tmp_path / "status.json")
    monkeypatch.setattr(m, "STATE_PATH", tmp_path / "hashes.json")
    monkeypatch.setattr(m, "BUDGET_SEC", -1)   # 開始時点で予算切れ
    called = []
    monkeypatch.setattr(m, "check_camera", lambda *a, **k: called.append(1) or {"state": "ok"})
    m.run()
    assert called == []
    saved = json.loads((tmp_path / "status.json").read_text(encoding="utf-8"))["statuses"]
    assert saved["c0"].get("prev") is True


def test_long_frozen_is_hidden_as_error():
    """画像が止まって30日を過ぎたら error（アプリで非表示）、それ未満は frozen のまま。"""
    from datetime import datetime, timezone
    from monitor.check import _hide_long_frozen
    now = datetime(2026, 10, 17, tzinfo=timezone.utc)
    r = {"state": "frozen", "frozen_since": "2024-10-31T03:02:09+00:00"}
    assert _hide_long_frozen(r, now)["state"] == "error"
    r = {"state": "frozen", "frozen_since": "2026-09-17T00:00:00+00:00"}
    assert _hide_long_frozen(r, now)["state"] == "error"   # ちょうど 30 日
    r = {"state": "frozen", "frozen_since": "2026-09-18T00:00:00+00:00"}
    assert _hide_long_frozen(r, now)["state"] == "frozen"  # 29 日
    assert _hide_long_frozen({"state": "ok", "frozen_since": None}, now)["state"] == "ok"


def test_pick_live_stream_with_match_words():
    """live_match があれば題名にその語を含む配信だけを候補にし、無ければ None（配信休止扱い）"""
    from monitor.check import pick_live_stream
    lives = [("AAAAAAAAAA1", "【LIVE】大阪・伊丹空港ライブカメラ 飛行機の離着陸"),
             ("BBBBBBBBBB2", "【LIVE】大阪・道頓堀ライブカメラ グリコ看板前の様子は？")]
    assert pick_live_stream(lives, "道頓堀 グリコ看板前", None, ["道頓堀"]) == "BBBBBBBBBB2"
    # 前回の枠が語に合わなければ維持しない（伊丹の枠を引き継がない）
    assert pick_live_stream(lives, "道頓堀 グリコ看板前", "AAAAAAAAAA1", ["道頓堀"]) == "BBBBBBBBBB2"
    # 大文字小文字は区別しない・複数語は OR
    assert pick_live_stream(lives, "x", None, ["ITAMI", "伊丹"]) == "AAAAAAAAAA1"
    assert pick_live_stream(lives, "道頓堀 グリコ看板前", None, ["戎橋"]) is None
    # match なしは従来どおり語の重なりで選ぶ
    assert pick_live_stream(lives, "道頓堀 グリコ看板前", None) == "BBBBBBBBBB2"


def test_mlit_roadinfo_publishes_large_image_and_thumb(monkeypatch):
    from crawler.sources.mlit_roadinfo import large_image_url
    small = "https://www.road-info-prvs.mlit.go.jp/roadinfo/img/doro_gazo/pc/20261102030000/s_8110C0010E.jpeg"
    assert large_image_url(small) == small.replace("/s_", "/")
    assert large_image_url("https://x/img/no_data.jpeg") == "https://x/img/no_data.jpeg"
    cam = {"id": "r", "feed": {"type": "mlit_roadinfo", "url": "https://x/pc/pcImage_81_1.html"},
           "source": {"page_url": "https://x/"}, "_resolved_image": {"url": small, "time": "2026-11-02 03:00:36"}}
    import monitor.check as chk
    monkeypatch.setattr(chk, "_check_still", lambda *a, **k: {"state": "ok", "last_ok_at": None, "http_status": 200,
                                                              "frozen_since": None, "consecutive_failures": 0})
    r = chk.check_camera(None, cam, {})
    assert r["image_url"] == small.replace("/s_", "/")
    assert r["thumb_url"] == small
    assert r["image_time"] == "2026-11-02 03:00:36"


_OEMBED_FULL = b'{"title":"Live Cam","author_url":"https://www.youtube.com/@x","html":"<iframe></iframe>"}'
_OEMBED_EMPTY = b'{"type":"video","html":"<iframe></iframe>"}'


def test_youtube_video_oembed_without_metadata_is_marked():
    """watch ページが読めない回で、oEmbed に題名もチャンネルも無ければ印を付けて保留で返す"""
    shell = FakeResponse(200, b"<html>shell</html>")
    state = {"last_ok_at": "2026-11-07T00:00:00+00:00"}
    r = check_camera(FakeSession([FakeResponse(200, _OEMBED_EMPTY), shell]), _yt_camera(), state)
    assert r["_oembed_empty"] is True
    assert r["state"] == "unknown" and r["consecutive_failures"] == 0
    # 題名が入っていれば、これまでどおり印なしの保留
    r = check_camera(FakeSession([FakeResponse(200, _OEMBED_FULL), shell]), _yt_camera(), state)
    assert "_oembed_empty" not in r and r["state"] == "unknown"


def test_slow_pages_are_checked_oldest_first_up_to_the_limit():
    # ウェザーニュースの個別ページは応答が遅く台数が多いので、1 回の監視では古い順に上限まで
    from monitor.main import limit_slow_pages

    wn = lambda i: {"id": f"w{i}", "feed": {"url": f"https://weathernews.jp/onebox/livecam/kanto/tokyo/{i}/"}}
    other = {"id": "o", "feed": {"url": "https://example.jp/a.jpg"}}
    cams = [wn(1), other, wn(2), wn(3)]
    state = {"w1": {"slow_checked_at": "2026-12-20T02:00:00+00:00"},
             "w3": {"slow_checked_at": "2026-12-19T00:00:00+00:00"}}
    got = limit_slow_pages(cams, state, "2026-12-20T06:00:00+00:00", max_per_run=2)
    assert [c["id"] for c in got] == ["o", "w2", "w3"]      # 未確認 → 古い順。ほかのカメラは残る
    assert state["w2"]["slow_checked_at"] == "2026-12-20T06:00:00+00:00"
    assert state["w1"]["slow_checked_at"] == "2026-12-20T02:00:00+00:00"
    # 次の回は w1 が先頭に来る
    got = limit_slow_pages(cams, state, "2026-12-20T06:30:00+00:00", max_per_run=1)
    assert [c["id"] for c in got] == ["w1", "o"]
    # 上限以内なら全部
    assert len(limit_slow_pages(cams, {}, "x", max_per_run=10)) == 4
