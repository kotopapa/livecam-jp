from tools.tsunami_areas import areas, names


def test_areas_flatten_lat_lng_and_sort_by_code():
    gj = {"features": [
        {"properties": {"code": "201"}, "geometry": {
            "type": "LineString", "coordinates": [[141.5, 40.5], [141.6, 40.61234567]]}},
        {"properties": {"code": "100"}, "geometry": {
            "type": "MultiLineString", "coordinates": [
                [[145.5976, 43.2217], [145.609, 43.2112]],
                [[146.0, 43.3]],  # 1 点だけの線は捨てる
            ]}},
        {"properties": {}, "geometry": {"type": "LineString", "coordinates": [[1, 2], [3, 4]]}},
        {"properties": {"code": "300"}, "geometry": {"type": "Point", "coordinates": [1, 2]}},
    ]}
    assert areas(gj) == [
        {"c": "100", "l": [[43.2217, 145.5976, 43.2112, 145.609]]},
        {"c": "201", "l": [[40.5, 141.5, 40.6123, 141.6]]},
    ]


def test_names_take_only_tsunami_area_rows():
    def row(ja, en, zh, zh_hant, ko, vi, table, code):
        r = [None] * 21
        r[3], r[4], r[5], r[6], r[7], r[11], r[19], r[20] = ja, en, zh, zh_hant, ko, vi, table, code
        return tuple(r)

    rows = [
        row("日本語", "英語", "簡", "繁", "韓", "越", "XMLコード表", "コード"),
        row("岩手県", "Iwate Prefecture", "岩手县", "岩手縣", "이와테현", "Tỉnh Iwate", "AreaTsunami", 210),
        row("岩手県", "Iwate", "岩手县", "岩手縣", "이와테현", "Iwate", "AreaForecast", 30000),
        row("津波警報", "Tsunami Warning", "海啸警报", "海嘯警報", "x", "y", None, None),
        (1, 2, 3),  # 短い行は無視
    ]
    assert names(rows) == {"210": {
        "ja": "岩手県", "en": "Iwate Prefecture", "zh": "岩手县",
        "zh_Hant": "岩手縣", "ko": "이와테현", "vi": "Tỉnh Iwate"}}
