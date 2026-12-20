"""掲載ページに「いまの画像」の URL が埋まっていて、その URL が毎回変わるサイトの解決。

feed.type は既存の `camidx_latest` を流用する（アプリの更新なしで出すため。monitor/main.py が
ホスト名で見分ける。宮城県 河川カメラと同じやり方）。feed.url が掲載ページ、feed.camera_ref が
ページ内でそのカメラを指す目印。1 ページに複数台が載るので、monitor はページごとに 1 回だけ取る。

- 広島市「道守人」（kouiki-nw.jp/<区>/）: 画像は
  `pic/image/Michimorito/<CA-番号>/<YYYYMMDD_HHMMSS>.jpg`（約 10 分ごとに新しいファイル）。
  camera_ref は `CA-012` の形
- 滋賀県道路公社 琵琶湖大橋（www.shiga-dourokousha.or.jp/）: トップページの
  `<img src='pg/live_photo/liveYYMMDDHHMMSSxx.jpg' id='live_picture'>`（約 1 分ごと）。
  camera_ref は `live_picture`
"""

from __future__ import annotations

import re
from urllib.parse import urljoin, urlparse

MICHIMORITO_HOST = "kouiki-nw.jp"
BIWAKO_HOST = "www.shiga-dourokousha.or.jp"
HOSTS = (MICHIMORITO_HOST, BIWAKO_HOST)

_MICHI_RE = re.compile(r"pic/image/Michimorito/(CA-\d+)/(\d{8})_(\d{6})\.jpg")
_BIWAKO_RE = re.compile(
    r"<img[^>]*src=['\"]([^'\"]*live(\d{12})\d*\.jpg)['\"][^>]*id=['\"]live_picture['\"]")


def is_page_latest(feed_url: str) -> bool:
    return urlparse(feed_url).netloc in HOSTS


def _stamp(ymd: str, hms: str) -> str:
    return f"{ymd[:4]}-{ymd[4:6]}-{ymd[6:8]} {hms[:2]}:{hms[2:4]}:{hms[4:6]}"


def resolve_all(page_url: str, html: str) -> dict[str, tuple[str, str]]:
    """掲載ページの HTML → {camera_ref: (最新画像URL, 撮影時刻 JST)}。"""
    host = urlparse(page_url).netloc
    out: dict[str, tuple[str, str]] = {}
    if host == MICHIMORITO_HOST:
        best: dict[str, tuple[str, str]] = {}
        for m in _MICHI_RE.finditer(html):
            ref, key = m.group(1), m.group(2) + m.group(3)
            if ref not in best or key > best[ref][0]:
                best[ref] = (key, m.group(0))
        for ref, (key, path) in best.items():
            out[ref] = (f"https://{MICHIMORITO_HOST}/{path}", _stamp(key[:8], key[8:]))
    elif host == BIWAKO_HOST:
        m = _BIWAKO_RE.search(html)
        if m:
            t = m.group(2)   # YYMMDDHHMMSS
            out["live_picture"] = (urljoin(page_url, m.group(1)), _stamp("20" + t[:6], t[6:]))
    return out
