#!/usr/bin/env sh
set -euo pipefail

: "${ODPT_GTFS_URL:?ODPT_GTFS_URL is required}"      # 例: https://api.odpt.org/api/v4/files/odpt/KyotoMunicipalTransportation/Kyoto_City_Bus_GTFS.zip?date=current
: "${ODPT_TOKEN:?ODPT_TOKEN is required}"            # ODPTのAPIトークン
: "${OSM_PBF_URL:?OSM_PBF_URL is required}"          # 例: https://download.geofabrik.de/asia/japan/kansai-latest.osm.pbf

BASE="/var/opentripplanner"
TMP="${BASE}/.tmp"
mkdir -p "$BASE" "$TMP"

echo "[fetch] Start: $(date -Iseconds)"

# --- 共通 curl オプション（再試行・タイムアウト・失敗で非0） ---
CURL_OPTS="--fail --location --show-error --retry 5 --retry-delay 2 --connect-timeout 20 --max-time 600"

# --- ODPT: GTFS (静的) ---
# Transitlandのメタデータにもある通り、ODPTは query_param に 'acl:consumerKey' を付ける仕様
# 参考: Authorization Parameter Name: acl:consumerKey
# https://api.odpt.org/... に ?date=current 等を併用可能
GTFS_OUT="${TMP}/gtfs.zip"
GTFS_URL_WITH_TOKEN="${ODPT_GTFS_URL}&acl:consumerKey=${ODPT_TOKEN}"

echo "[fetch] Downloading GTFS from ODPT..."
curl $CURL_OPTS "$GTFS_URL_WITH_TOKEN" -o "$GTFS_OUT"

# zip の妥当性チェック（壊れたzipを弾く）
if ! unzip -tq "$GTFS_OUT" >/dev/null 2>&1; then
  echo "[error] Invalid GTFS zip (corrupted or not a zip)."
  exit 1
fi

# --- Geofabrik: OSM (PBF) ---
OSM_OUT="${TMP}/osm.pbf"
echo "[fetch] Downloading OSM PBF from Geofabrik..."
curl $CURL_OPTS "$OSM_PBF_URL" -o "$OSM_OUT"

# ざっくりなPBF検査（ヘッダ存在/サイズ>1MB）
if [ ! -s "$OSM_OUT" ] || [ "$(wc -c < "$OSM_OUT")" -lt 1048576 ]; then
  echo "[error] OSM PBF seems too small or empty."
  exit 1
fi
# osmium があればより厳密に
if command -v osmium >/dev/null 2>&1; then
  if ! osmium fileinfo -e "$OSM_OUT" >/dev/null 2>&1; then
    echo "[error] OSM PBF failed osmium validation."
    exit 1
  fi
fi

# --- 原子的入替（途中ファイルを見せない） ---
mv -f "$GTFS_OUT" "${BASE}/gtfs.zip"
mv -f "$OSM_OUT"  "${BASE}/osm.pbf"
rm -rf "$TMP"

echo "[fetch] Files:"
ls -lh "${BASE}/gtfs.zip" "${BASE}/osm.pbf"

echo "[fetch] Done: $(date -Iseconds)"
