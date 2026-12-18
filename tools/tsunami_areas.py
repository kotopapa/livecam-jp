"""津波予報区（66 区域）の海岸線を、アプリ同梱アセットに書く。

気象庁 `bosai/common/const/geojson/tsunami.json`（気象庁の津波の地図が海岸線を
塗るのに使う GeoJSON。区域コード `properties.code` と MultiLineString）を
`app/assets/data/tsunami_areas.json` に書く。アプリの災害速報タブは、津波警報・
注意報・予報の対象区域（`bosai/tsunami/data/list.json` の `kind[].code`）の
海岸線に近いカメラを、この線との距離で選ぶ（`app/lib/data/tsunami_areas.dart`）。

- 出力: `areas[]` の `c`＝区域コード、`l`＝線ごとの `[緯度, 経度, 緯度, 経度, …]`
  （小数 4 桁。入れ子を減らして小さくする）
- 区域の名前 `n`（ja / en / zh / zh_Hant / ko / vi）は気象庁「多言語辞書」
  （`jma_multilingual.xlsx` のシート「多言語辞書（本体）」、XMLコード表が AreaTsunami の行）
  から転記する。自由訳はしない。辞書を読むのに openpyxl が要る
- 津波予報区の見直しは数年に一度なので、年 1 回程度回せば足りる

usage: python -m tools.tsunami_areas [--geojson tsunami.json] [--dict jma_multilingual.xlsx]
"""
from __future__ import annotations

import argparse
import json
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "app" / "assets" / "data" / "tsunami_areas.json"
GEOJSON_URL = "https://www.jma.go.jp/bosai/common/const/geojson/tsunami.json"
DICT_URL = "https://www.data.jma.go.jp/developer/jma_multilingual.xlsx"
DICT_SHEET = "多言語辞書（本体）"
# 辞書の列（0 始まり）: 日本語・英語・中国語(簡体字)・中国語(繁体字)・韓国語・ベトナム語
NAME_COLUMNS = {"ja": 3, "en": 4, "zh": 5, "zh_Hant": 6, "ko": 7, "vi": 11}
CODE_TABLE_COLUMN, CODE_COLUMN = 19, 20
UA = {"User-Agent": "LiveCamJP/1.0 (+https://kotopapa.github.io/livecam-jp/)"}


def areas(geojson: dict) -> list[dict]:
    """区域コード順に、線を [緯度, 経度, …] の平らな配列にして返す"""
    by_code: dict[str, list[list[float]]] = {}
    for ft in geojson.get("features", []):
        code = str((ft.get("properties") or {}).get("code") or "")
        geom = ft.get("geometry") or {}
        if not code:
            continue
        if geom.get("type") == "LineString":
            lines = [geom.get("coordinates") or []]
        elif geom.get("type") == "MultiLineString":
            lines = geom.get("coordinates") or []
        else:
            continue
        for line in lines:
            flat: list[float] = []
            for pt in line:
                flat += [round(float(pt[1]), 4), round(float(pt[0]), 4)]
            if len(flat) >= 4:
                by_code.setdefault(code, []).append(flat)
    return [{"c": c, "l": by_code[c]} for c in sorted(by_code)]


def names(rows) -> dict[str, dict[str, str]]:
    """多言語辞書の行から、区域コード → 言語ごとの名前 を作る"""
    out: dict[str, dict[str, str]] = {}
    for r in rows:
        if len(r) <= CODE_COLUMN or "AreaTsunami" not in str(r[CODE_TABLE_COLUMN] or ""):
            continue
        code = str(r[CODE_COLUMN] or "").strip()
        n = {k: str(r[i]).strip() for k, i in NAME_COLUMNS.items() if r[i]}
        if code and n.get("ja"):
            out[code] = n
    return out


def read_dict_rows(path: Path) -> list[tuple]:
    import openpyxl  # 辞書を読むときだけ要る

    wb = openpyxl.load_workbook(path, read_only=True)
    return list(wb[DICT_SHEET].iter_rows(values_only=True))


def _fetch(url: str) -> bytes:
    with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=60) as r:
        return r.read()


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--geojson", help="取得済みの tsunami.json（省略時は気象庁から取得）")
    ap.add_argument("--dict", help="取得済みの jma_multilingual.xlsx（省略時は気象庁から取得）")
    args = ap.parse_args()
    if args.geojson:
        gj = json.loads(Path(args.geojson).read_text(encoding="utf-8"))
    else:
        gj = json.loads(_fetch(GEOJSON_URL).decode("utf-8"))
    out = areas(gj)
    if len(out) < 60:
        raise SystemExit(f"区域が少なすぎる（{len(out)}）。配信元の形式が変わった可能性")
    if args.dict:
        dict_path = Path(args.dict)
    else:
        import tempfile

        dict_path = Path(tempfile.mkdtemp()) / "jma_multilingual.xlsx"
        dict_path.write_bytes(_fetch(DICT_URL))
    by_code = names(read_dict_rows(dict_path))
    missing = [a["c"] for a in out if a["c"] not in by_code]
    if missing:
        raise SystemExit(f"多言語辞書に名前の無い区域: {missing}")
    out = [{"c": a["c"], "n": by_code[a["c"]], "l": a["l"]} for a in out]
    OUT.write_text(json.dumps({
        "generated": datetime.now(timezone.utc).strftime("%Y-%m-%d"),
        "source": "気象庁 津波予報区・多言語辞書",
        "areas": out,
    }, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8")
    print(f"{len(out)} 区域・{sum(len(a['l']) for a in out)} 本 → {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
