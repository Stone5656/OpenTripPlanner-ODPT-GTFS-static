#!/bin/sh
set -euo pipefail

BASE="/var/opentripplanner"
mkdir -p "$BASE"

echo "[fetch] Downloading static GTFS from ODPT..."
# ODPTはトークンをクエリ 'acl:consumerKey' で渡す
curl -fL "${ODPT_GTFS_URL}&acl:consumerKey=${ODPT_TOKEN}" -o "${BASE}/gtfs.zip"

echo "[fetch] Downloading OSM (PBF) from Geofabrik..."
curl -fL "${OSM_PBF_URL}" -o "${BASE}/osm.pbf"

# 任意：基本的なサイズ/存在チェック
echo "[fetch] Files:"
ls -lh "${BASE}/gtfs.zip" "${BASE}/osm.pbf"
