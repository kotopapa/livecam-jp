"""重大災害のプッシュ通知送信（GitHub Actionsから10分間隔で実行）。

- 震度5弱以上の地震（気象庁 quake/list.json）→ FCMトピック 'quake5'
- 特別警報の新規発表（気象庁 warning/map.json）→ FCMトピック 'special-warning'(全国) と 'special-warning-<prefJIS>'(都道府県別)
- 危険警報（警戒レベル4相当）→ 'danger-warning'(-<prefJIS>)
- 大雪警報・暴風雪警報 → 'snow-warning'(-<prefJIS>)。雪には危険警報の区分が無く、特別警報まで
  通知が無かったため 2026-11-23 に追加（アプリ側は別スイッチで購読する）。
  市区町村単位は 'snow-warning-<気象庁の市町村等コード7桁>'（同じ県でも山沿いと平野で
  発表が分かれるため）。発表中の管理は state の active_snow_muni

通知済み管理は data/bosai_notify_state.json（変更時のみコミットされる）。
認証は FIREBASE_SERVICE_ACCOUNT（既存のランキング集計と同じ鍵）。
"""
from __future__ import annotations

import json
import os
import sys
from datetime import datetime, timedelta, timezone

import google.auth.transport.requests
import requests
from google.oauth2 import service_account

JST = timezone(timedelta(hours=9))
STATE_PATH = "data/bosai_notify_state.json"
QUAKE_URL = "https://www.jma.go.jp/bosai/quake/data/list.json"
WARNING_URL = "https://www.jma.go.jp/bosai/warning/data/r8/map.json"  # 旧warning/map.jsonは2026-05で凍結
# 指定河川洪水予報（発表中の報の配列。無ければ []）。氾濫危険情報=レベル4相当、氾濫発生情報=レベル5相当
AREA_URL = "https://www.jma.go.jp/bosai/common/const/area.json"  # 市町村等コード→名称
FLOOD_URL = "https://www.jma.go.jp/bosai/flood/data/r8/flood_xml.json"

STRONG_INTENSITY = {"5-", "5+", "6-", "6+", "7"}
# 震度→通知対象トピック（クライアントは選択レベルの1トピックだけ購読する）
INTENSITY_TOPICS = {
    "5-": ["quake5"],
    "5+": ["quake5", "quake5up"],
    "6-": ["quake5", "quake5up", "quake6low"],
    "6+": ["quake5", "quake5up", "quake6low"],
    "7":  ["quake5", "quake5up", "quake6low"],
}
INTENSITY_LABEL = {"5-": "5弱", "5+": "5強", "6-": "6弱", "6+": "6強", "7": "7"}
SPECIAL_WARNINGS = {
    "32": "暴風雪特別警報", "33": "大雨特別警報", "34": "洪水特別警報",
    "35": "暴風特別警報", "36": "大雪特別警報", "37": "波浪特別警報",
    "38": "高潮特別警報", "39": "土砂災害特別警報",
}
# 2026-05-28新体系の「危険警報」(警戒レベル4相当)。danger-warning系トピックに送る
DANGER_WARNINGS = {
    "43": "大雨危険警報", "44": "洪水危険警報",
    "48": "高潮危険警報", "49": "土砂災害危険警報",
}
# 大雪警報・暴風雪警報。snow-warning系トピックに送る（特別警報・危険警報とは別の購読）
SNOW_WARNINGS = {"02": "暴風雪警報", "06": "大雪警報"}
PREF_NAMES = {
    "01": "北海道", "02": "青森県", "03": "岩手県", "04": "宮城県", "05": "秋田県",
    "06": "山形県", "07": "福島県", "08": "茨城県", "09": "栃木県", "10": "群馬県",
    "11": "埼玉県", "12": "千葉県", "13": "東京都", "14": "神奈川県", "15": "新潟県",
    "16": "富山県", "17": "石川県", "18": "福井県", "19": "山梨県", "20": "長野県",
    "21": "岐阜県", "22": "静岡県", "23": "愛知県", "24": "三重県", "25": "滋賀県",
    "26": "京都府", "27": "大阪府", "28": "兵庫県", "29": "奈良県", "30": "和歌山県",
    "31": "鳥取県", "32": "島根県", "33": "岡山県", "34": "広島県", "35": "山口県",
    "36": "徳島県", "37": "香川県", "38": "愛媛県", "39": "高知県", "40": "福岡県",
    "41": "佐賀県", "42": "長崎県", "43": "熊本県", "44": "大分県", "45": "宮崎県",
    "46": "鹿児島県", "47": "沖縄県",
}


def fcm_token(sa_info: dict) -> tuple[str, str]:
    creds = service_account.Credentials.from_service_account_info(
        sa_info,
        scopes=["https://www.googleapis.com/auth/firebase.messaging"])
    creds.refresh(google.auth.transport.requests.Request())
    return creds.token, sa_info["project_id"]


def send_push(token: str, project: str, topic: str,
              title: str, body: str, tab: str = "", collapse: str = "") -> None:
    """tab: アプリが通知タップ時に開く災害速報内タブ('quake'|'warning'|'')
    collapse: 同じ値の通知は端末で1件に置き換わる（iOS は apns-collapse-id、
    Android は notification.tag）。複数トピックを購読している人に同じ発表を
    何通も並べないために使う"""
    apns_headers = {"apns-priority": "10"}
    android_notification = {"channel_id": "bosai", "sound": "default"}
    if collapse:
        apns_headers["apns-collapse-id"] = collapse
        android_notification["tag"] = collapse
    r = requests.post(
        f"https://fcm.googleapis.com/v1/projects/{project}/messages:send",
        headers={"Authorization": f"Bearer {token}"},
        json={"message": {
            "topic": topic,
            "notification": {"title": title, "body": body},
            "data": {"screen": "bosai", "tab": tab},
            "apns": {"headers": apns_headers,
                     "payload": {"aps": {"sound": "default"}}},
            # Android: 省電力(Doze)中でも即時配信する high 優先度と、アプリが
            # 起動時に作る重要度「高」のチャンネル bosai（無いと「その他」に落ちる）
            "android": {"priority": "high",
                        "notification": android_notification},
        }},
        timeout=30)
    r.raise_for_status()
    print(f"push sent [{topic}] {title} / {body}")


def content_collapse(topic: str, title: str, body: str) -> str:
    """全国・都道府県トピックの通知をまとめる目印。宛先と文面から作るので、同じ発表を
    誤って 2 回送っても同じ値になり、端末で 1 件に置き換わる（2026-12-26）。
    文面が違えば別の値なので、別の発表は別の通知として並ぶ"""
    import hashlib
    digest = hashlib.sha1(f"{topic}|{title}|{body}".encode("utf-8")).hexdigest()
    return f"w-{digest[:20]}"


def _fetch_json(url: str):
    """気象庁JSONを取得。HTTPエラー・非JSON応答(メンテ画面等)は None を返し、
    呼び出し側でそのチェックだけ見送る（1系統の障害で通知処理全体を落とさない）"""
    try:
        r = requests.get(url, timeout=30)
        if r.status_code != 200:
            print(f"取得失敗 {url}: HTTP {r.status_code}", file=sys.stderr)
            return None
        return r.json()
    except (requests.RequestException, ValueError) as e:
        print(f"取得失敗 {url}: {type(e).__name__}: {e}", file=sys.stderr)
        return None


def load_state() -> dict:
    try:
        return json.load(open(STATE_PATH, encoding="utf-8"))
    except FileNotFoundError:
        return {"notified_quakes": [], "active_special": []}


_INTENSITY_ORDER = {"5-": 0, "5+": 1, "6-": 2, "6+": 3, "7": 4}

_EPOCH_JST = datetime(1970, 1, 1, tzinfo=JST)


def parse_jma_time(value: str | None) -> datetime:
    """気象庁JSONの時刻文字列をJSTのaware datetimeにして返す。

    通常 `at` は "2026-08-30T05:12:00+09:00" のようにオフセット付きだが、
    - オフセットが欠けた表記 → naive になり aware との比較で TypeError（通知が全滅する）
    - "Z" 付きの表記 → そのまま表示すると本文の時刻が9時間ずれる
    のどちらも起こしうるため、naiveはJSTとみなし、awareは必ずJSTへ変換する。
    解釈不能な値は epoch(JST) を返し、`since` 比較で古い扱いになる。
    """
    try:
        dt = datetime.fromisoformat((value or "").replace("Z", "+00:00"))
    except ValueError:
        return _EPOCH_JST
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=JST)
    return dt.astimezone(JST)


def check_quakes(state: dict) -> list[tuple[str, str, str, list[str]]]:
    """未通知の震度5弱以上を返す [(eid, title, body, topics)]。

    list.json は同一地震(eid)を複数報（震度速報/震源情報/震源・震度情報）で
    掲載するため、eidでまとめて1通にする。震度速報は anm(震源地名)・mag が
    空文字列なので、埋まっている報を優先して本文を作る。
    """
    out = []
    quakes = _fetch_json(QUAKE_URL)
    if quakes is None:  # 気象庁側の一時障害。今回は地震チェックを見送り次回に持ち越す
        return out
    since = datetime.now(JST) - timedelta(hours=3)
    notified = set(state["notified_quakes"])
    groups: dict[str, list[dict]] = {}
    for e in quakes:
        eid = str(e.get("eid", ""))
        if not eid or eid in notified:
            continue
        groups.setdefault(eid, []).append(e)
    for eid, entries in groups.items():
        strong = [e.get("maxi", "") for e in entries
                  if e.get("maxi", "") in STRONG_INTENSITY]
        if not strong:
            continue
        maxi = max(strong, key=lambda m: _INTENSITY_ORDER[m])
        # 震源地名→M→報告時刻の順で埋まっている報を採用する
        best = max(entries, key=lambda e: (
            bool(e.get("anm")), bool(e.get("mag")), e.get("rdt", "")))
        at = parse_jma_time(best.get("at"))
        if at < since:  # 古い地震は通知しない（初回実行時の大量通知防止）
            continue
        label = INTENSITY_LABEL.get(maxi, maxi)
        title = f"震度{label}の地震が発生しました"
        place = best.get("anm") or ""
        mag = best.get("mag") or ""
        detail = (f"M{mag}・" if mag else "") + f"{at.strftime('%H:%M')}頃"
        head = f"{place}で震度{label}" if place else f"震度{label}を観測"
        body = f"{head}（{detail}）。周辺のライブカメラを確認できます"
        out.append((eid, title, body, INTENSITY_TOPICS.get(maxi, ["quake5"])))
    return out


def _latest_reports(reports: list) -> list[dict]:
    """官署×報種別ごとの最新報だけを返す（check_special_warnings の説明を参照）"""
    latest: dict[tuple[str, str], dict] = {}
    for rep in reports:
        key = (rep.get("publishingOffice", ""), rep.get("dataTypeCode", ""))
        dt = rep.get("reportDatetime", "")
        if key not in latest or dt > latest[key].get("reportDatetime", ""):
            latest[key] = rep
    return list(latest.values())


def check_snow_municipalities(state: dict, reports: list | None
                              ) -> tuple[list[tuple[str, str, str]], list[str] | None]:
    """市区町村単位の大雪警報・暴風雪警報の新規発表 [(市町村等コード, 警報コード, 警報名)] と
    現在の発表中キー（"<市町村等コード>:<警報コード>"）を返す。

    - 取得失敗（reports が None）のときは状態を変えない（キーは None を返す）
    - state に active_snow_muni が無い初回は、発表中を覚えるだけで通知しない
    - 特別警報から警報への切り替えは新規発表として通知しない
    """
    if reports is None:
        return [], None
    current: set[str] = set()
    plain: set[str] = set()
    for rep in _latest_reports(reports):
        for area in (rep.get("warning") or {}).get("class20Items") or []:
            code = str(area.get("areaCode", ""))
            if len(code) != 7 or code[:2] not in PREF_NAMES:
                continue
            for w in area.get("kinds") or []:
                wc = w.get("code", "")
                status = w.get("status", "")
                if wc in SNOW_WARNINGS and status != "解除" and "なし" not in status:
                    current.add(f"{code}:{wc}")
                    if "から" not in status:
                        plain.add(f"{code}:{wc}")
    if "active_snow_muni" not in state:
        return [], sorted(current)
    previous = set(state["active_snow_muni"])
    out = []
    for key in sorted(current - previous):
        if key in plain:
            code, wc = key.split(":")
            out.append((code, wc, SNOW_WARNINGS[wc]))
    return out, sorted(current)


def snow_report_stamps(reports: list | None) -> dict[str, str]:
    """都道府県ごとの、大雪警報・暴風雪警報を含む最新報の発表時刻（数字 12 桁）。
    市区町村通知の collapse に入れる。送信時刻ではなく発表時刻を使うので、同じ発表を
    誤って 2 回送っても端末では 1 件に置き換わる（2026-12-26: 送信時刻の「分」を
    入れていたため、1 分おきに送られた同じ通知が 2 件並んだ）"""
    stamps: dict[str, str] = {}
    for rep in _latest_reports(reports or []):
        dt = "".join(ch for ch in str(rep.get("reportDatetime", "")) if ch.isdigit())[:12]
        if not dt:
            continue
        for area in (rep.get("warning") or {}).get("class20Items") or []:
            pref = str(area.get("areaCode", ""))[:2]
            for w in area.get("kinds") or []:
                status = w.get("status", "")
                if (w.get("code", "") in SNOW_WARNINGS and status != "解除"
                        and "なし" not in status and dt > stamps.get(pref, "")):
                    stamps[pref] = dt
    return stamps


MUNI_NAMES_SHOWN = 4


def municipality_pushes(events: list[tuple[str, str, str]],
                        names: dict[str, str], stamp: str | dict[str, str] = ""
                        ) -> list[tuple[str, str, str, str]]:
    """市区町村単位の通知を作る。返り値: [(topic, title, body, collapse)]。

    トピックは市区町村ごとだが、同じ県の通知は題名をそろえ、同じ collapse を付ける。
    同じ県で市区町村を複数選んでいる人には、端末で1件に置き換わって見える
    （2026-11-23。3つ選んでいて同時に発表されると3通並んでいた）。
    本文は、そのトピックの市区町村を先頭に、同じ県で同時に発表された市区町村を並べる。
    どの1通が残っても、選んだ市区町村が含まれた文面になる。
    names: 市町村等コード→名称（引けないときは都道府県名だけにする）
    stamp: collapse に入れる発表回の識別子（回が変われば別の通知として並ぶ）。
           都道府県コード→識別子の辞書でも渡せる（snow_report_stamps）"""
    by_pref: dict[str, dict[str, set[str]]] = {}
    for code, _, name in events:
        by_pref.setdefault(code[:2], {}).setdefault(code, set()).add(name)
    pushes = []
    for pref in sorted(by_pref):
        areas = by_pref[pref]
        kinds = "・".join(sorted(set().union(*areas.values())))
        title = f"{kinds}が発表されました"
        st = stamp.get(pref, "") if isinstance(stamp, dict) else stamp
        collapse = f"snow-{pref}-{st}" if st else f"snow-{pref}"
        for code in sorted(areas):
            ordered = [code] + [c for c in sorted(areas) if c != code]
            shown = [names.get(c, "") for c in ordered]
            shown = [n for n in shown if n][:MUNI_NAMES_SHOWN]
            rest = len(areas) - len(shown)
            place = PREF_NAMES[pref] + "・".join(shown)
            if shown and rest > 0:
                place += f" ほか{rest}市町村"
            pushes.append((f"snow-warning-{code}", title,
                           f"{place}に{kinds}{TAIL}", collapse))
    return pushes


def fetch_municipality_names() -> dict[str, str]:
    data = _fetch_json(AREA_URL)
    c20 = (data or {}).get("class20s") if isinstance(data, dict) else None
    if not isinstance(c20, dict):
        return {}
    return {code: str((v or {}).get("name") or "") for code, v in c20.items()}


_UNSET = object()


def check_special_warnings(state: dict, reports=_UNSET
                           ) -> tuple[list[tuple[str, str, str]], list[str]]:
    """新規発表の特別警報 [(title, body, prefJIS)] と現在の発表中リストを返す。
    r8形式: 発表報ログの配列。官署は気象警報(VPWW55)と土砂災害(VPWW56)等を
    別々の報として出すため、官署×報種別ごとに最新報を採用して合算する
    （官署単位だと同時刻の土砂災害報が落ちる。2026-08-23石垣島で実際に発生）。"""
    if reports is _UNSET:
        reports = _fetch_json(WARNING_URL)
    if reports is None:  # 取得失敗時は状態を変えない（解除扱いにして再通知させない）
        return [], sorted(state["active_special"])
    current: set[str] = set()  # "pref:code"
    # 雪の警報のうち、通常の発表・継続の地域があるもの。県内すべてが「特別警報から警報」
    # への切り替えのときは、新規発表として通知しない
    plain_snow: set[str] = set()
    for rep in _latest_reports(reports):
        warning = rep.get("warning") or {}
        for area in warning.get("class10Items") or []:
            code = area.get("areaCode", "")
            pref = code[:2]
            if pref not in PREF_NAMES:
                continue
            for w in area.get("kinds") or []:
                wc = w.get("code", "")
                status = w.get("status", "")
                if (wc in SPECIAL_WARNINGS or wc in DANGER_WARNINGS
                        or wc in SNOW_WARNINGS) \
                        and status != "解除" and "なし" not in status:
                    current.add(f"{pref}:{wc}")
                    if wc in SNOW_WARNINGS and "から" not in status:
                        plain_snow.add(f"{pref}:{wc}")
    previous = set(state["active_special"])
    out = []
    for key in sorted(current - previous):
        pref, wc = key.split(":")
        if wc in SPECIAL_WARNINGS:
            out.append((pref, wc, "special", SPECIAL_WARNINGS[wc]))
        elif wc in SNOW_WARNINGS:
            if key in plain_snow:
                out.append((pref, wc, "snow", SNOW_WARNINGS[wc]))
        else:
            out.append((pref, wc, "danger", DANGER_WARNINGS[wc]))
    return out, sorted(current)


def check_flood_forecasts(state: dict) -> tuple[list[tuple[str, str, str, str]], list[str]]:
    """指定河川洪水予報の新規発表 [(prefJIS, code, family, 名称)] と現在の発表中キーを返す。

    氾濫危険情報（コード40台）は danger（レベル4相当）、氾濫発生情報（50台）は special
    （レベル5相当）として、気象警報と同じトピックへ流す。キーは "<pref>:flood<band>:<riverCode>"
    で active_special に同居させる（気象警報のキー "<pref>:<code>" とは衝突しない）。
    取得失敗時は前回のキーを保って再通知を防ぐ。"""
    previous = set(state["active_special"])
    kept = sorted(k for k in previous if ":flood" in k)
    reports = _fetch_json(FLOOD_URL)
    if reports is None or not isinstance(reports, list):
        return [], kept
    current: dict[str, tuple[str, str, str, str]] = {}
    for rep in reports:
        if not isinstance(rep, dict) or rep.get("infoType") == "訓練":
            continue
        item = rep.get("item") if isinstance(rep.get("item"), dict) else {}
        code = str(item.get("code") or rep.get("status") or "")
        river = str(rep.get("riverName") or "")
        river_code = str(rep.get("riverCode") or "")
        if not code or not river or not river_code:
            continue
        if code.startswith("5"):
            family, band, kind = "special", "5", "氾濫発生情報"
        elif code.startswith("4"):
            family, band, kind = "danger", "4", "氾濫危険情報"
        else:
            continue
        prefs = {str(c)[:2] for c in (rep.get("class20s") or []) if len(str(c)) >= 2}
        if not prefs:
            # 2026-09-20 善福寺川の実発表: class20s が無く officeCodes(130000=東京)だけ
            # だったため対象なし扱いになり送信されなかった。官署コードの先頭2桁で補う
            prefs = {str(o)[:2] for o in (rep.get("officeCodes") or []) if len(str(o)) >= 2}
        for pref in sorted(prefs):
            if pref not in PREF_NAMES:
                continue
            key = f"{pref}:flood{band}:{river_code}"
            current[key] = (pref, f"flood{band}", family, f"{river}の{kind}")
    out = [current[k] for k in sorted(current) if k not in previous]
    return out, sorted(current)


TAIL = "。周辺のライブカメラを確認できます"


def aggregate_warning_pushes(events: list[tuple[str, str, str, str]]
                             ) -> list[tuple[str, str, str]]:
    """同一チェック内の新規発表を、送信トピックごとに1通へ集約する。

    events: [(prefJIS, code, family, 警報名)]
    返り値: [(topic, title, body)]。
    - 全国トピック({family}-warning)はfamilyごとに必ず1通
    - 都道府県別トピックは県ごとに1通（同県の複数種別は連結）
    """
    pushes: list[tuple[str, str, str]] = []
    for family, generic, tag in (("special", "特別警報", ""),
                                 ("danger", "危険警報", "（警戒レベル4相当）"),
                                 ("snow", "大雪警報・暴風雪警報", "")):
        evs = sorted([e for e in events if e[2] == family])
        if not evs:
            continue
        names = sorted({e[3] for e in evs})
        pref_names = [PREF_NAMES[p] for p in sorted({e[0] for e in evs})]
        if len(names) == 1:
            title = f"{names[0]}が発表されました{tag}"
            shown = "・".join(pref_names[:8])
            if len(pref_names) > 8:
                shown += f" ほか{len(pref_names) - 8}県"
            body = f"{shown}に{names[0]}{TAIL}"
        else:
            title = f"{generic}が発表されました{tag}"
            pairs = [f"{PREF_NAMES[p]}に{n}" for p, _, _, n in evs]
            shown = "、".join(pairs[:3])
            if len(pairs) > 3:
                shown += f" ほか{len(pairs) - 3}件"
            body = f"{shown}{TAIL}"
        pushes.append((f"{family}-warning", title, body))

        by_pref: dict[str, list[str]] = {}
        for p, _, _, n in evs:
            by_pref.setdefault(p, []).append(n)
        for p in sorted(by_pref):
            ns = sorted(set(by_pref[p]))
            if len(ns) == 1:
                title = f"{ns[0]}が発表されました{tag}"
            else:
                title = f"{ns[0]}ほか{len(ns) - 1}件が発表されました{tag}"
            body = f"{PREF_NAMES[p]}に{'・'.join(ns)}{TAIL}"
            pushes.append((f"{family}-warning-{p}", title, body))
    return pushes


def main() -> int:
    sa_raw = os.environ.get("FIREBASE_SERVICE_ACCOUNT", "")
    if not sa_raw:
        print("FIREBASE_SERVICE_ACCOUNT 未設定のためスキップ")
        return 0
    state = load_state()
    quake_events = check_quakes(state)
    reports = _fetch_json(WARNING_URL)
    warning_events, current_special = check_special_warnings(state, reports)
    muni_events, current_muni = check_snow_municipalities(state, reports)
    flood_events, current_flood = check_flood_forecasts(state)
    # 気象警報のキーと洪水予報のキーは同じ active_special に同居させる
    current_special = sorted(
        {k for k in current_special if ":flood" not in k} | set(current_flood))
    warning_events = warning_events + flood_events

    changed = False
    if quake_events or warning_events or muni_events:
        token, project = fcm_token(json.loads(sa_raw))
        for eid, title, body, topics in quake_events:
            for topic in topics:
                send_push(token, project, topic, title, body, tab="quake",
                          collapse=f"quake-{eid}"[:64])
            state["notified_quakes"].append(eid)
            changed = True
        # 同一チェック内の複数発表はトピックごとに1通へ集約する
        # (全国購読者への連打防止)。special=レベル5 / danger=レベル4 / snow=大雪・暴風雪の警報
        for topic, title, body in aggregate_warning_pushes(warning_events):
            send_push(token, project, topic, title, body, tab="warning",
                      collapse=content_collapse(topic, title, body))
            changed = True
        if muni_events:
            # 市区町村単位は通数が多い。1通の失敗で残りと状態の保存を止めない
            # （止めると次回に全通を送り直してしまう）
            for topic, title, body, collapse in municipality_pushes(
                    muni_events, fetch_municipality_names(),
                    snow_report_stamps(reports)):
                try:
                    send_push(token, project, topic, title, body,
                              tab="warning", collapse=collapse)
                except requests.RequestException as e:
                    print(f"push 失敗 [{topic}]: {type(e).__name__}: {e}",
                          file=sys.stderr)
            changed = True
    if current_muni is not None:
        if current_muni != state.get("active_snow_muni"):
            changed = True
        state["active_snow_muni"] = current_muni
    if sorted(current_special) != sorted(state["active_special"]):
        changed = True
    state["active_special"] = current_special
    state["notified_quakes"] = state["notified_quakes"][-200:]

    # stateは毎回書き出す（コミットは差分があるときだけワークフロー側で行う）
    json.dump(state, open(STATE_PATH, "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)
    print("state updated" if changed else "変化なし")
    return 0


if __name__ == "__main__":
    sys.exit(main())
