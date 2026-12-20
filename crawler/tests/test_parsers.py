"""フィクスチャ（実サイトの保存HTML/JSON）に対するパーサ回帰テスト。

サイト構造が変わって取れなくなったときは、まずフィクスチャを再取得して
差分を見ること（SPEC 11: パーサごとにテストHTMLをフィクスチャで保持）。
"""

import json
from pathlib import Path

from crawler.normalize import dedupe, normalize_name
from crawler.sources import kawabou
from crawler.sources.base import CameraCandidate
from crawler.validate import validate_camera_record

FIXTURES = Path(__file__).parent / "fixtures"


def test_extract_scam_ids():
    html = (FIXTURES / "mlit_ktr_keihin_tamagawa.html").read_text(encoding="utf-8")
    ids = kawabou.extract_scam_ids_from_html(html)
    assert len(ids) >= 20, f"多摩川ページから20件以上のscamIdが取れるはず: {len(ids)}"
    assert 221320015 in ids


def test_candidate_from_obsinfo():
    obs = json.loads((FIXTURES / "kawabou_scam_221320015.json").read_text(encoding="utf-8"))["obsInfo"]
    cand = kawabou.candidate_from_obsinfo(obs, 221320015, id_prefix="mlit-ktr")
    assert cand is not None
    assert cand.feed_type == "still_image"
    assert cand.feed_url.startswith("https://cam.river.go.jp/")
    assert cand.coord_accuracy == "exact"
    assert abs(cand.lat - 35.5367) < 0.01
    assert cand.prefecture == "14"
    assert cand.municipality == "14130"      # 川崎市
    assert cand.river_or_route == "多摩川"

    rec = cand.to_record("2026-08-17")
    assert validate_camera_record(rec) == []


def test_pref_jis_hokkaido():
    assert kawabou.pref_jis(101) == "01"
    assert kawabou.pref_jis(105) == "01"
    assert kawabou.pref_jis(4701) == "47"


def test_normalize_name():
    assert normalize_name("１.多摩川河口水位観測所（川崎市川崎区殿町）") == "多摩川河口水位観測所"
    assert normalize_name("田園調布（上）ライブカメラ") == "田園調布"


def _cand(id_, name, url, lat=None, lng=None):
    return CameraCandidate(
        id=id_, name=name, category="river", prefecture="13",
        feed_type="still_image", feed_url=url, operator="x",
        page_url="https://example.jp/", attribution="出典：x",
        lat=lat, lng=lng)


def test_dedupe_url_exact():
    a = _cand("a-1", "多摩川A", "https://cam.example.jp/1.jpg")
    b = _cand("b-1", "多摩川A別名", "https://cam.example.jp/1.jpg")
    assert [c.id for c in dedupe([a, b])] == ["a-1"]


def test_dedupe_near_similar_flags_but_keeps():
    a = _cand("a-1", "田園調布(上)", "https://cam.example.jp/1.jpg", 35.5942, 139.6647)
    b = _cand("b-1", "田園調布（上）", "https://cam.example.jp/2.jpg", 35.59421, 139.66471)
    out = dedupe([a, b])
    assert len(out) == 2
    assert "重複疑い" in out[0].review_note and "重複疑い" in out[1].review_note


def test_tokyo_suibo_csv():
    from crawler.sources.tokyo_suibo import parse_csv
    text = (FIXTURES / "tokyo_suibo_cameras.csv").read_text(encoding="utf-8")
    rows = parse_csv(text)
    assert len(rows) >= 100, f"東京都水防は100台以上のはず: {len(rows)}"
    r = rows[0]
    assert r["name"] == "飯田橋" and r["river"] == "神田川"
    assert r["video_id"] == "8p11ESAA15w"
    assert abs(r["lat"] - 35.70286) < 0.001


def test_youtube_live_streams_extract():
    from crawler.sources.youtube_live import (clean_title, extract_live_streams,
                                              stable_id)
    html = (FIXTURES / "youtube_live_streams.html").read_text(encoding="utf-8")
    streams = extract_live_streams(html)
    assert dict(streams) == {"AbC123xYz01": "【ライブ配信】那賀川 加茂谷",
                             "DeF456uVw02": "肱川 野村ダム左岸直下流 ライブカメラ"}
    assert clean_title("【ライブ配信】那賀川 加茂谷") == "那賀川 加茂谷"
    assert clean_title("肱川 野村ダム左岸直下流 ライブカメラ") == "肱川 野村ダム左岸直下流"
    # 安定ID: videoIdに依存せず、タイトルが同じなら同じID
    a = stable_id("skr", "UC1", "那賀川 加茂谷")
    assert a == stable_id("skr", "UC1", "那賀川 加茂谷")
    assert a != stable_id("skr", "UC1", "別の地点")


def test_refresh_approved_feeds():
    from crawler.main import refresh_approved_feeds
    cam = {"id": "yt-skr-abc", "feed": {"type": "youtube_video", "url": "OLD_ID"},
           "fallback": {"type": "web_page", "url": "https://youtube.com/watch?v=OLD_ID"},
           "last_updated": "2026-08-01"}
    rec = {"id": "yt-skr-abc", "feed": {"type": "youtube_video", "url": "NEW_ID"},
           "fallback": {"type": "web_page", "url": "https://youtube.com/watch?v=NEW_ID"},
           "last_updated": "2026-08-18"}
    n = refresh_approved_feeds([cam], [rec])
    assert n == 1 and cam["feed"]["url"] == "NEW_ID"
    assert cam["fallback"]["url"].endswith("NEW_ID")
    # still_image は対象外
    cam2 = {"id": "x", "feed": {"type": "still_image", "url": "a.jpg"}}
    rec2 = {"id": "x", "feed": {"type": "still_image", "url": "b.jpg"}}
    assert refresh_approved_feeds([cam2], [rec2]) == 0


def test_kkr_youtube_channels():
    from crawler.sources.mlit_youtube import extract_channels
    html = (FIXTURES / "mlit_kkr_youtube.html").read_text(encoding="utf-8",
                                                          errors="replace")
    channels = extract_channels(html, "https://www.kkr.mlit.go.jp/river/bousai/livecamera.html")
    ids = {c for c, _ in channels if c.startswith("UC")}
    assert len(ids) >= 14, f"近畿は14水系チャンネル以上のはず: {len(ids)}"
    assert "UCUGXTjGtxRHyoeTHHXCBSqg" in ids   # 淀川・宇治川


def test_curated_youtube_yaml():
    from crawler.sources.curated_youtube import CuratedYoutubeParser, load_curated
    cams = load_curated()
    assert len(cams) >= 15
    ids = [c["id"] for c in cams]
    assert len(ids) == len(set(ids)), "IDは一意であること"
    assert all(c.get("operator") for c in cams), "運営者不明のカメラは載せない"
    result = CuratedYoutubeParser().discover(None)
    assert len(result.candidates) == len(cams) and not result.errors
    shibuya = next(c for c in result.candidates if c.id == "curated-shibuya-ann")
    assert shibuya.feed_type == "youtube_video" and shibuya.coord_accuracy == "approx"
    assert validate_camera_record(shibuya.to_record("2026-08-18")) == []


def test_muni_youtube_extract():
    from crawler.sources.muni_youtube import (categorize_yokosuka, clean_spot_name,
                                               extract_video_links)
    html = (FIXTURES / "muni_ohtawara.html").read_text(encoding="utf-8", errors="replace")
    links = extract_video_links(html, "https://www.city.ohtawara.tochigi.jp/docs/2013082781499/")
    ids = dict(links)
    assert "OLLd7YiM3Tk" in ids, "蛇尾橋のvideoIdが取れるはず"
    assert len(ids) >= 8

    yoko = (FIXTURES / "muni_yokosuka_area01.html").read_text(encoding="utf-8", errors="replace")
    ylinks = extract_video_links(yoko, "https://www.city.yokosuka.kanagawa.jp/camera/area_01/index.html")
    assert len(ylinks) >= 9
    assert clean_spot_name("蛇尾橋付近（外部リンク）") == "蛇尾橋付近"

    # 横須賀市の災害監視カメラ（海岸・漁港・道路・河川混在）は地点名から振り分ける
    assert categorize_yokosuka("長浜海岸") == "coast"
    assert categorize_yokosuka("長井漁港（本港）") == "port"
    assert categorize_yokosuka("浦賀港") == "port"
    assert categorize_yokosuka("上町3丁目交差点") == "road"
    assert categorize_yokosuka("国道16号 コースカ前") == "road"
    assert categorize_yokosuka("湘南鷹取跨線橋付近") == "road"
    assert categorize_yokosuka("川間川") == "river"
    assert categorize_yokosuka("ヴェルニー公園") == "other"
    assert categorize_yokosuka("佐島（芦名）") == "other"


def test_mbc_webcam_extract():
    from crawler.sources.mbc_webcam import categorize, extract_cameras
    html = (FIXTURES / "mbc_webcam.html").read_text(encoding="utf-8", errors="replace")
    cams = extract_cameras(html)
    assert len(cams) >= 80, f"MBCはcamTitle付き85地点のはず: {len(cams)}"
    titles = [c["camTitle"] for c in cams]
    assert "国道10号 竜ヶ水" in titles
    assert categorize("国道10号 竜ヶ水", None) == "road"
    assert categorize("桜島（牛根麓）", None) == "volcano"
    assert categorize("甲突川", "甲突川") == "river"


def test_hbc_webcam_extract():
    from crawler.sources.hbc_webcam import extract_point, extract_point_links
    html = (FIXTURES / "hbc_cam_list.html").read_text(encoding="utf-8", errors="replace")
    links = extract_point_links(html, "https://www.hbc.co.jp/info-cam/cam_list.html")
    assert len(links) >= 15
    assert ("https://www.hbc.co.jp/info-cam/sapporo.html", "札幌") in links

    sap = (FIXTURES / "hbc_cam_sapporo.html").read_text(encoding="utf-8", errors="replace")
    img, lat, lng = extract_point(sap)
    assert img == "sapporohd"
    # !2z（マーカー実位置のDMS）を優先して使う。!2d/!3d はビューポート中心で
    # ズームによっては海上など大きくずれる（稚内で経度1.1度西など）
    assert abs(lat - 43.061194) < 1e-6 and abs(lng - 141.352389) < 1e-6


def test_hbc_webcam_marker_dms_decode():
    from crawler.sources.hbc_webcam import decode_marker_dms
    # 43°03'40.3"N 141°21'08.6"E の base64
    assert decode_marker_dms("NDPCsDAzJzQwLjMiTiAxNDHCsDIxJzA4LjYiRQ") == \
        (43.061194, 141.352389)
    assert decode_marker_dms("not-base64!!") is None


def test_kaiho_webcam_extract():
    from crawler.sources.kaiho_webcam import GAZOU_RE, LINK_RE, NAME_COORDS
    hub = (FIXTURES / "kaiho_live.html").read_text(encoding="utf-8", errors="replace")
    links = [(u, t.strip()) for u, t in LINK_RE.findall(hub)]
    assert len(links) == 12
    names = {t for _, t in links}
    assert names <= set(NAME_COORDS), f"対応表にない地点: {names - set(NAME_COORDS)}"

    point = (FIXTURES / "kaiho_point.html").read_text(encoding="utf-8", errors="replace")
    m = GAZOU_RE.search(point)
    assert m and m.group(1).endswith("gazou/tsurugisaki_lt.jpg")


def test_toyama_road_parse():
    from crawler.sources.toyama_road import parse_master
    raw = (FIXTURES / "toyama_camera_master.json").read_text(encoding="utf-8")
    cams = parse_master(raw)
    assert len(cams) == 5
    num, rec = cams[0]
    assert num.isdigit()
    assert float(rec["lat"]) > 35 and float(rec["lng"]) > 136
    assert rec["path"] == "kl/camimg/"


def test_hiroshima_road_parse():
    from crawler.sources.hiroshima_road import parse_list
    html = (FIXTURES / "hiroshima_camera_list.html").read_text(encoding="utf-8")
    cams = parse_list(html)
    assert len(cams) >= 10
    first = cams[0]
    assert first["id"].isdigit()
    assert first["point"]
    assert first["titen"]  # 住所（ジオコーディングに使う）


def test_fukushima_road_parse():
    from crawler.sources.fukushima_road import parse_cameras
    html = (FIXTURES / "fukushima_aizu.html").read_bytes().decode("cp932", "replace")
    cams = parse_cameras(html)
    assert len(cams) >= 8
    byid = {c["id"]: c for c in cams}
    assert byid["63"]["name"] == "三島町 宮下"
    assert byid["63"]["route"] == "国道252号"


def test_curated_world_yaml():
    from crawler.sources.curated_world import CuratedWorldParser, load_world
    cams = load_world()
    assert len(cams) >= 30
    ids = [c["id"] for c in cams]
    assert len(ids) == len(set(ids))
    result = CuratedWorldParser().discover(None)
    assert len(result.candidates) == len(cams) and not result.errors
    c = result.candidates[0]
    assert c.prefecture == "99" and c.country and len(c.country) == 2
    assert validate_camera_record(c.to_record("2026-08-19")) == []


def test_curated_world_channel_and_embed(monkeypatch, tmp_path):
    from crawler.sources import curated_world as cw
    y = tmp_path / "w.yaml"
    y.write_text(
        "cameras:\n"
        "  - id: world-t1\n    name: A\n    operator: op\n    country: GB\n    channel_id: UCx\n    lat: 51.0\n    lng: 0.0\n"
        "  - id: world-t2\n    name: B\n    operator: op\n    country: PA\n    video_id: vid1\n    embed: false\n    lat: 9.0\n    lng: -79.0\n"
        "  - id: world-t3\n    name: C\n    operator: op\n    country: US\n    video_id: vid2\n    lat: 40.0\n    lng: -74.0\n",
        encoding="utf-8")
    monkeypatch.setattr(cw, "load_world", lambda path=None: __import__("yaml").safe_load(y.read_text(encoding="utf-8"))["cameras"])
    res = cw.CuratedWorldParser().discover(None)
    by = {c.id: c for c in res.candidates}
    assert by["world-t1"].feed_type == "youtube_channel" and by["world-t1"].feed_url == "UCx"
    assert by["world-t1"].fallback_url == "https://www.youtube.com/channel/UCx/live"
    assert by["world-t2"].feed_type == "web_page" and by["world-t2"].feed_url == "https://www.youtube.com/watch?v=vid1"
    assert by["world-t3"].feed_type == "youtube_video" and by["world-t3"].feed_url == "vid2"
    for c in by.values():
        assert validate_camera_record(c.to_record("2026-09-23")) == []


def test_shimane_road_parse():
    from crawler.sources.shimane_road import parse_points
    raw = (FIXTURES / "shimane_point.json5").read_text(encoding="utf-8")
    pts = parse_points(raw)
    assert len(pts) >= 100
    p = pts[0]
    assert p["point_id"] == "0101" and p["name"] == "大川端"
    assert 34 < p["lat"] < 37 and 131 < p["lng"] < 134


def test_ishikawa_road_parse():
    from crawler.sources.ishikawa_road import parse_master
    raw = (FIXTURES / "ishikawa_camera_master.json").read_text(encoding="utf-8")
    cams = parse_master(raw)
    assert len(cams) == 5
    assert cams[0]["pointName"] and cams[0]["latitude"] > 36


def test_gifu_road_parse():
    from crawler.sources.gifu_road import image_map, parse_vals
    master = parse_vals((FIXTURES / "gifu_camera_master.json").read_text(encoding="utf-8"))
    cam = parse_vals((FIXTURES / "gifu_camera.json").read_text(encoding="utf-8"))
    assert len(master) == 5
    imgs = image_map(cam)
    assert imgs and all(v.startswith("img/camera/") for v in imgs.values())


def test_fukui_road_filter():
    from crawler.sources.fukui_road import is_target, parse_cameras
    cams = parse_cameras((FIXTURES / "fukui_cameras.json").read_text(encoding="utf-8"))
    assert len(cams) == 8
    assert not is_target("中日本高速")
    assert not is_target("福井河川国道")
    assert not is_target("滋賀県　高島土木事務所")
    assert is_target("福井土木事務所")
    assert is_target("鯖江市")


def test_myoko_xml_parse():
    from crawler.sources.muni_road import MYOKO_CAM_RE
    xml = (FIXTURES / "myoko_clist.xml").read_text(encoding="utf-8")
    cams = MYOKO_CAM_RE.findall(xml)
    assert len(cams) >= 10
    title, cid, adr, lat, lng, lgimg = cams[0]
    assert float(lat) > 36 and lgimg.startswith("https://media.jcv.co.jp/")


def test_gujo_city_owned_only():
    from crawler.sources.muni_road import GUJO_RE
    html = (FIXTURES / "gujo_livecamera.html").read_text(encoding="utf-8", errors="replace")
    hits = GUJO_RE.findall(html)
    assert 2 <= len(hits) <= 8
    assert any("庁舎" in name for _, name in hits)


def test_minamioguni_labels():
    from crawler.sources.muni_road import parse_oguni
    html = (FIXTURES / "minamioguni_webcam.html").read_text(encoding="utf-8", errors="replace")
    pairs = dict(parse_oguni(html))
    assert len(pairs) >= 10
    assert pairs.get("kurokawa-road.jpg", "").startswith("黒川温泉")


def test_miyagi_region_parse():
    from crawler.sources.miyagi_road import parse_region
    html = (FIXTURES / "miyagi_hokubu.html").read_text(encoding="utf-8", errors="replace")
    items = parse_region(html)
    assert len(items) >= 3
    slug, name, img = items[0]
    assert img.startswith("img/") and name


def test_curated_still_yaml():
    from crawler.sources.curated_still import CuratedStillParser, load_curated
    cams = load_curated()
    assert len(cams) >= 50
    ids = [c["id"] for c in cams]
    assert len(ids) == len(set(ids)), "IDは一意であること"
    assert all(c.get("operator") for c in cams), "運営者不明のカメラは載せない"
    assert all(c.get("image_url", "").startswith("http") for c in cams)
    result = CuratedStillParser().discover(None)
    assert len(result.candidates) == len(cams) and not result.errors
    dam = next(c for c in result.candidates if c.category == "dam")
    assert dam.feed_type == "still_image" and dam.coord_accuracy == "approx"
    assert validate_camera_record(dam.to_record("2026-08-21")) == []


def test_iwate_road_xml():
    from crawler.sources.iwate_road import IwateRoadParser, parse_points
    xml = (FIXTURES / "iwate_cameralist.xml").read_text(encoding="utf-8")
    pts = parse_points(xml)
    assert len(pts) == 3
    name, lat, lng, cid = pts[0]
    assert name == "相ノ沢 網張温泉線(滝沢市)" and cid == "014008"
    assert 38 < lat < 41 and 140 < lng < 142

    class S:
        def fetch(self, url):
            class P:
                ok = True
                status = 200
                text = xml
            return P()
    result = IwateRoadParser().discover(S())
    assert len(result.candidates) == 3
    c = result.candidates[0]
    assert c.feed_url == "https://www.douro.com/camera_img/014008_i.php"
    assert validate_camera_record(c.to_record("2026-08-21")) == []


def test_saga_road_json():
    import json as _json
    from crawler.sources.saga_road import SagaRoadParser
    rows = (FIXTURES / "saga_maps1.json").read_text(encoding="utf-8")

    class S:
        def fetch(self, url):
            class P:
                ok = url.endswith("maps1.json")
                status = 200 if url.endswith("maps1.json") else 404
                text = rows
            return P()
    result = SagaRoadParser().discover(S())
    assert len(result.candidates) == 10
    c = next(x for x in result.candidates if x.id == "saga-road-sa-010")
    assert c.feed_url.endswith("/camimage/data/sa-010.jpg")
    assert 32 < c.lat < 34 and 129 < c.lng < 131
    assert validate_camera_record(c.to_record("2026-08-21")) == []


def test_ehime_road_json():
    from crawler.sources.ehime_road import EhimeRoadParser
    body = (FIXTURES / "ehime_maps.json").read_text(encoding="utf-8")

    class S:
        def fetch(self, url):
            class P:
                ok = True
                status = 200
                text = body
            return P()
    result = EhimeRoadParser().discover(S())
    assert len(result.candidates) == 3
    c = result.candidates[0]
    assert c.feed_url.endswith("_resent_png.jpg") and c.prefecture == "38"
    assert 32 < c.lat < 35 and 131 < c.lng < 134
    assert validate_camera_record(c.to_record("2026-08-21")) == []


def test_kobe_river_parser():
    from crawler.sources.kobe_river import KobeRiverParser
    top = ('<a href="/kawa-camera/kyoku/01">高橋川 深江橋</a>'
           '<a href="/kawa-camera/kyoku/13">有馬川 公園橋</a>')
    detail = '<a href="https://maps.google.co.jp/maps?ll=34.721324,135.291457&amp;z=17">位置</a>'

    class S:
        def fetch(self, url):
            class P:
                ok = True
                status = 200
                text = detail if "kyoku" in url else top
            return P()
    result = KobeRiverParser().discover(S())
    assert len(result.candidates) == 2
    c = result.candidates[0]
    assert c.id == "kobe-river-01" and c.lat == 34.721324
    assert c.feed_url.endswith("/images/camera/mobile/01.jpg")
    assert validate_camera_record(c.to_record("2026-08-21")) == []


def test_aichi_kasen_parser():
    from crawler.sources.aichi_kasen import (AichiKasenParser, address_hint,
                                             parse_address, parse_list)
    lst = ("<a href='CameraList_1.html'>a</a><a href='CameraList_8.html'>b</a>"
           "<div class='camera-mini-image'> <div class='camera-mini-image-header'>新川（新川下之一色）</div> "
           "<div class='camera-mini-image-container'><a href='CameraImage_1_100001.html' target='_blank'>"
           "<img src='Images/CameraImage/C0110111.jpg?time=20261122130913' /></a></div></div>")
    lst8 = lst.replace("100001", "800001").replace("C0110111", "C0810001").replace("新川（新川下之一色）", "柳生川（花田）")
    detail = "<tr><th>住所</th><td>\n <span>名古屋市中川区下之一色町字三角地内</span></td></tr>"
    assert parse_list(lst)[0] == {"id": "100001", "name": "新川（新川下之一色）",
                                  "page": "CameraImage_1_100001.html",
                                  "image": "Images/CameraImage/C0110111.jpg"}
    assert parse_address(detail) == "名古屋市中川区下之一色町字三角地内"
    assert address_hint("名古屋市中川区下之一色町字三角地内") == "愛知県名古屋市中川区下之一色町字三角"

    class S:
        def fetch(self, url):
            class P:
                ok = True
                status = 200
                text = detail if "CameraImage_" in url else (lst8 if "List_8" in url else lst)
            return P()
    result = AichiKasenParser().discover(S())
    assert [c.id for c in result.candidates] == ["aichi-kasen-100001", "aichi-kasen-800001"]
    c = result.candidates[0]
    assert c.feed_url == "https://www.kasen-aichi.jp/Images/CameraImage/C0110111.jpg"
    assert c.river_or_route == "新川" and c.address_hint.startswith("愛知県名古屋市")
    assert validate_camera_record(c.to_record("2026-11-22")) == []


def test_miyazaki_kasen_parser():
    from crawler.sources.miyazaki_kasen import (MiyazakiKasenParser, image_url,
                                                parse_list, parse_map)
    lst = ("""<script>var sitenolist={
            "key81":"城の下橋(簡易)","key340":"東郷町下三ヶ(楠森橋)","key356":"祝子川大野地区"
            };
            var rnamelist={"key81":"大淀川","key340":"耳川","key356":"祝子川"};
            var addlist={"key81":"都城市　高城町","key340":"日向市","key356":"延岡市"};
            var managelist={"key81":"3","key340":"3","key356":"3"};
            var obslist={"key81":"81","key340":"340","key356":"356"};
            var actionlist={"key81":"","key340":"","key356":"2"};</script>""")
    mp = ('<img alt="" src="../map_data_www/itv_ken_000.jpg">'
          '<div class="site1" style="position:absolute;left:189px;top:392px;" id="camera1" '
          'na="城の下橋(簡易)" rivna="大淀川" c314="都城市" c308="1">')
    cams = parse_list(lst)
    assert [c["id"] for c in cams] == [81, 340, 356] and cams[2]["maintenance"]
    assert cams[0]["name"] == "城の下橋（簡易）" and cams[0]["address"] == "都城市 高城町"
    assert parse_map(mp) == {("城の下橋（簡易）", "大淀川"): (189, 392)}
    assert image_url(81).endswith("/camera/CamData/Now081.jpg")
    assert image_url(340).endswith("/cameraData/now/now_340.jpg")

    class S:
        def fetch(self, url):
            class P:
                ok = True
                status = 200
                text = mp if "SelectMap" in url else lst
            return P()
    result = MiyazakiKasenParser().discover(S())
    assert [c.id for c in result.candidates] == ["miyazaki-kasen-81", "miyazaki-kasen-340"]   # 保守中は拾わない
    c, d = result.candidates
    assert c.name == "大淀川 城の下橋（簡易）" and c.coord_accuracy == "approx"
    assert 31.7 < c.lat < 31.8 and 131.0 < c.lng < 131.2
    assert d.lat is None and d.address_hint == "宮崎県日向市"      # 設置図に無ければ住所から
    assert validate_camera_record(c.to_record("2026-11-22")) == []


def test_miyagi_kasen_parser():
    from crawler.sources.miyagi_kasen import (CAMERAS, MiyagiKasenParser, image_url,
                                              resolve_form, resolve_stamp)
    html = ('<img id="camera_latestTime_img" src="http://www.dobokusougou.pref.miyagi.jp/camera/'
            'miyagi/area1_cam2_20261122153945.jpg">')
    assert resolve_stamp(html) == ("20261122153945", "2026-11-22T15:39:45+09:00")
    assert resolve_stamp("<html></html>") is None
    assert image_url("area4_cam47", "20261122153945") == (
        "https://www.dobokusougou.pref.miyagi.jp/camera/miyagi/area4_cam47_20261122153945.jpg")
    assert resolve_form("104100001")["kansokuPointId"] == "104100001"
    assert len({c[0] for c in CAMERAS}) == len({c[3] for c in CAMERAS}) == len(CAMERAS) == 40

    class S:
        def fetch(self, url):
            class P:
                ok = True
                status = 200
                text = " ".join(f"kansokuPointId=1041000{n:02d}" for n in range(1, 43))
            return P()
    result = MiyagiKasenParser().discover(S())
    assert result.errors == [] and len(result.candidates) == 40
    c = next(x for x in result.candidates if x.id == "miyagi-kasen-01")
    assert c.name == "迫川 佐沼" and c.feed_type == "camidx_latest" and c.camera_ref == "area1_cam2"
    assert c.feed_url.endswith("kansokuPointId=104100001")
    assert validate_camera_record(c.to_record("2026-11-22")) == []


def test_thr_camxml_resolver():
    from crawler.sources.thr_camxml import resolve_image_url
    xml = ("<Camera><ObservationDate>2026/08/21-19:20</ObservationDate>"
           "<PictureFilenameHistorical>202608211920.jpg"
           "</PictureFilenameHistorical></Camera>")
    url, at = resolve_image_url(
        "https://www2.thr.mlit.go.jp/shinjyou/zaou_live/video/okama.xml", xml)
    assert url == ("https://www2.thr.mlit.go.jp/shinjyou/zaou_live/video/"
                   "okama/202608211920.jpg")
    assert at == "2026-08-21T19:20:00+09:00"
    assert resolve_image_url("x.xml", "<Camera/>") is None


def test_fukuoka_city_river():
    from crawler.sources.fukuoka_city_river import (FukuokaCityRiverParser,
                                                    extract_geojson)
    html = (FIXTURES / "fukuoka_bousai_top.html").read_text(encoding="utf-8")
    data = extract_geojson(html)
    assert data and len(data["features"]) == 2

    class S:
        def fetch(self, url):
            class P:
                ok = True
                status = 200
                text = html
            return P()
    result = FukuokaCityRiverParser().discover(S())
    assert len(result.candidates) == 1
    c = result.candidates[0]
    assert c.id == "fukuoka-city-c205" and c.name == "雨水橋"
    assert c.lat == 33.63075 and c.feed_url.endswith("c205/moboImage.jpg")
    assert validate_camera_record(c.to_record("2026-08-22")) == []


def test_camidx_latest_resolver():
    from crawler.sources.thr_camxml import resolve_camidx_url
    idx = "20260821194000\n20260821193800\n"
    url, at = resolve_camidx_url(
        "https://mizubousai.city.yokohama.lg.jp/wdata/camera/546718/546718_latest.idx", idx)
    assert url == ("https://mizubousai.city.yokohama.lg.jp/wdata/camera/"
                   "546718/546718_20260821194000.jpg")
    assert at == "2026-08-21T19:40:00+09:00"
    assert resolve_camidx_url("x_latest.idx", "no ts") is None


def test_saitama_flood_parser():
    import json as _json
    from crawler.sources.saitama_flood import (SaitamaFloodParser,
                                               resolve_image_urls)
    resolved = resolve_image_urls('{"001": "2026-08-21 19:50:00"}')
    assert resolved["001"][0] == ("https://www.flood-info.city.saitama.jp/"
                                  "camera/001/20260821/202608211950.jpg")
    assert resolved["001"][1] == "2026-08-21T19:50:00+09:00"

    place = _json.dumps([
        {"place_no": 1, "name": "滝沼川（排水機場）", "address": "西区宝来1798",
         "camera_flg": True, "lat": 35.9189, "lng": 139.5559},
        {"place_no": 2, "name": "水位のみ", "camera_flg": False,
         "lat": 35.9, "lng": 139.5},
    ])

    class S:
        def fetch(self, url):
            class P:
                ok = True
                status = 200
                text = place
            return P()
    result = SaitamaFloodParser().discover(S())
    assert len(result.candidates) == 1
    c = result.candidates[0]
    assert c.id == "saitama-flood-001" and c.camera_ref == "001"
    assert validate_camera_record(c.to_record("2026-08-22")) == []


def test_tochigi_road_menu():
    from crawler.sources.tochigi_road import TochigiRoadParser, parse_menu
    html = (FIXTURES / "tochigi_menu.html").read_text(encoding="utf-8")
    rows = parse_menu(html)
    assert len(rows) >= 55, f"栃木は60台規模のはず: {len(rows)}"
    assert ("宇都宮市", "001", "宮の内アンダー") in rows

    class S:
        def fetch(self, url):
            class P:
                ok = True
                status = 200
                text = html
            return P()
    result = TochigiRoadParser().discover(S())
    assert len(result.candidates) >= 55
    c = next(x for x in result.candidates if x.id == "tochigi-road-001")
    assert c.feed_url.endswith("Portable/001_1.jpg")
    assert c.address_hint.startswith("栃木県宇都宮市")
    assert validate_camera_record(c.to_record("2026-08-22")) == []


def test_tochigi_road_map_coordinates():
    """地域別地図のアイコン位置→緯度経度。宇都宮環状線のアンダーが環状道路上に乗ること"""
    from crawler.sources.tochigi_road import (TochigiRoadParser, icon_to_latlng,
                                              map_coordinates, parse_map_icons)
    html = (FIXTURES / "tochigi_map07.html").read_text(encoding="utf-8")
    icons = parse_map_icons(html)
    assert icons["001"] == (209, 171) and icons["032"] == (190, 10)
    coords = map_coordinates({"map07": html, "map99": html})
    # 今泉アンダー: OSM の同名地点 36.56336,139.89943 から 400m 以内
    lat, lng = coords["034"]
    assert abs(lat - 36.56336) < 0.004 and abs(lng - 139.89943) < 0.005
    # 宮環・ミレニアム上戸祭アンダー: OSM 36.59090,139.86252
    lat, lng = coords["032"]
    assert abs(lat - 36.59090) < 0.004 and abs(lng - 139.86252) < 0.005
    assert icon_to_latlng("map07", 209, 171) == coords["001"]

    menu = (FIXTURES / "tochigi_menu.html").read_text(encoding="utf-8")

    class S:
        def fetch(self, url):
            class P:
                ok = True
                status = 200
                text = html if "/map/map07.html" in url else (
                    "" if "/map/map" in url else menu)
            return P()
    result = TochigiRoadParser().discover(S())
    c = next(x for x in result.candidates if x.id == "tochigi-road-034")
    assert c.coord_accuracy == "approx" and c.address_hint is None
    assert abs(c.lat - 36.56336) < 0.004
    other = next(x for x in result.candidates if x.id == "tochigi-road-008")
    assert other.lat is None and other.address_hint.startswith("栃木県日光市")


def test_shizuoka_doboku():
    from crawler.sources.shizuoka_doboku import parse_site
    html = (FIXTURES / "shizuoka_numadu.html").read_text(encoding="utf-8")
    rows = parse_site(html)
    assert len(rows) >= 14, f"沼津は15台のはず: {len(rows)}"
    path, title, label = rows[0]
    assert path == "numadu/01_funabara/cam_funabara.jpg"
    assert "船原" in title and label.endswith("船原")


def test_refresh_approved_feeds_syncs_live_match():
    from crawler.main import refresh_approved_feeds
    cam = {"id": "c1", "feed": {"type": "youtube_channel", "url": "UCx"}}
    rec = {"id": "c1", "feed": {"type": "youtube_channel", "url": "UCx", "live_match": ["道頓堀"]}}
    assert refresh_approved_feeds([cam], [rec]) == 1
    assert cam["feed"]["live_match"] == ["道頓堀"]
    assert refresh_approved_feeds([cam], [rec]) == 0
    rec["feed"].pop("live_match")
    assert refresh_approved_feeds([cam], [rec]) == 1
    assert "live_match" not in cam["feed"]


def test_curated_youtube_live_match(monkeypatch):
    import crawler.sources.curated_youtube as cy
    rows = [
        {"id": "a", "name": "道頓堀", "operator": "MBS", "channel_id": "UCx", "live_match": "道頓堀",
         "lat": 34.6, "lng": 135.5},
        {"id": "b", "name": "伊丹", "operator": "MBS", "channel_id": "UCx", "live_match": ["伊丹", "Itami"],
         "lat": 34.7, "lng": 135.4},
        {"id": "c", "name": "単独", "operator": "X", "video_id": "VVVVVVVVVV1", "live_match": "無視される",
         "lat": 35.0, "lng": 135.0},
    ]
    monkeypatch.setattr(cy, "load_curated", lambda: rows)
    res = cy.CuratedYoutubeParser().discover(None)
    feeds = {c.id: c.to_record("2026-10-28")["feed"] for c in res.candidates}
    assert feeds["a"]["live_match"] == ["道頓堀"]
    assert feeds["b"]["live_match"] == ["伊丹", "Itami"]
    assert "live_match" not in feeds["c"]


def test_page_latest_resolves_changing_image_urls():
    from crawler.sources.page_latest import is_page_latest, resolve_all
    html = (FIXTURES / "michimorito_asakita.html").read_text(encoding="utf-8")
    hits = resolve_all("https://kouiki-nw.jp/asakita/", html)
    assert len(hits) == 2
    url, when = hits["CA-012"]
    assert url == "https://kouiki-nw.jp/pic/image/Michimorito/CA-012/20261220_173001.jpg"
    assert when == "2026-12-20 17:30:01"
    top = (FIXTURES / "biwako_top.html").read_text(encoding="utf-8")
    url, when = resolve_all("https://www.shiga-dourokousha.or.jp/", top)["live_picture"]
    assert url == "https://www.shiga-dourokousha.or.jp/pg/live_photo/live26122017365400.jpg"
    assert when == "2026-12-20 17:36:54"
    assert is_page_latest("https://kouiki-nw.jp/saeki/")
    assert not is_page_latest("https://mizubousai.city.yokohama.lg.jp/x_latest.idx")
    # 同じカメラの画像が複数並んでいたら新しいほうを採る
    two = html + '<img src="https://kouiki-nw.jp/pic/image/Michimorito/CA-012/20261220_174001.jpg">'
    assert resolve_all("https://kouiki-nw.jp/asakita/", two)["CA-012"][1] == "2026-12-20 17:40:01"
    assert resolve_all("https://kouiki-nw.jp/asakita/", "<html></html>") == {}
