# 🗺️ OpenTripPlanner × ODPT GTFS-static 構築環境

## 📘 概要

このリポジトリは、**ODPT（東京都交通局等の公共交通データ）からGTFS-staticデータを自動取得**し、
**OpenTripPlanner (OTP)** サーバーを Docker Compose で起動するための構成です。

MobilityData公式の「[Setting up an OpenTripPlanner App](https://www.mobilitydatadev.com/article/setting-up-an-opentripplanner-otp-app)」を基にしています。

---

## 📂 ディレクトリ構成

```
.
├── README.md
├── config
│   ├── build-config.json      # GTFS / OSM データビルド設定
│   └── router-config.json     # サーバー運用設定
├── docker-compose.yml          # OTPサーバー構成（参考: MobilityData公式）
└── scripts
    └── fetch.sh               # ODPT GTFS-static データ取得スクリプト
```

> ⚠️ **重要:**
> `data` ディレクトリは `.gitignore` 対象のためツリーには表示されませんが、
> OTPのビルドとサーバー起動に必須です。**絶対に削除しないでください。**

---

## ⚙️ 環境要件

| ソフトウェア         | バージョン目安  |
| -------------- | -------- |
| Docker Engine  | 24.x 以上  |
| Docker Compose | v2.20 以上 |
| bash           | 5.x 以上   |
| curl / unzip   | 必須       |

---

## 🧱 セットアップ手順

### 1️⃣ dataディレクトリの準備

OTPが使用するビルド用データを格納するディレクトリを用意します。

```bash
mkdir -p data
chmod 777 data
```

> 💡 `fetch.sh` でODPTのGTFSデータを保存するため、書き込み権限（777）が必要です。

---

### 2️⃣ ODPTデータの取得

`scripts/fetch.sh` は ODPT の GTFS-static データを自動的にダウンロードします。
このスクリプトを実行すると `data/` 配下に `.zip` ファイルが配置されます。

```bash
bash scripts/fetch.sh
```

---

### 3️⃣ OTPグラフのビルド

ダウンロード済みデータをもとに、OTPのルーティンググラフを生成します。

```bash
docker compose run --rm otp --build /var/otp/data
```

ビルド完了後、`data/graph.obj` が生成されます。

---

### 4️⃣ サーバーの起動

```bash
docker compose up
```

起動後、OTPは `http://localhost:8080/` でアクセス可能です。
GraphQLエンドポイント: `http://localhost:8080/otp/routers/default/index/graphql`

### 5️⃣ サーバー起動の確認

```bash
# すべての停留所名を取得する例（GTFS GraphQL）
curl --request POST \
  --url http://localhost:8080/otp/routers/default/index/graphql \
  --header 'Content-Type: application/json' \
  --data '{"query":"query { stops { gtfsId name } }"}'
```

---

## 🧩 設定ファイル概要

| ファイル                        | 役割                                       |
| --------------------------- | ---------------------------------------- |
| `config/build-config.json`  | OSM/GTFSの取り込み設定・メモリ最適化など                 |
| `config/router-config.json` | API動作設定（デフォルトルーター、キャッシュ設定等）              |
| `docker-compose.yml`        | OTPコンテナ構成。`volumes`で`data`と`config`をマウント |
| `scripts/fetch.sh`          | ODPTのGTFSデータをダウンロード・更新                   |

---

## 🔍 よくあるトラブルと対処

| 症状                          | 原因              | 対処法                          |
| --------------------------- | --------------- | ---------------------------- |
| `Permission denied: ./data` | 権限不足            | `chmod 777 data` を再実行        |
| `No GTFS data found`        | `fetch.sh` 実行漏れ | `bash scripts/fetch.sh` を再実行 |
| `OTP exited with code 1`    | `graph.obj` 未生成 | ビルド手順を再実行                    |

---

## 📚 参考資料

* [MobilityData: Setting up an OpenTripPlanner App](https://www.mobilitydatadev.com/article/setting-up-an-opentripplanner-otp-app)
* [OpenTripPlanner Official Docs](https://docs.opentripplanner.org/en/latest/)
* [ODPT API / GTFS-static](https://developer.odpt.org/)

---

## 🛑 注意事項

* **`data`ディレクトリは絶対に削除しないでください。**

  * 削除すると再ダウンロード・再ビルドが必要になります。
* **fetch.sh** は書き込み可能な `data/` を前提に動作します。
* ODPTデータは定期的に更新されるため、定期的な再取得を推奨します。

---

## 🚀 今後の拡張予定

* GTFS-RT（リアルタイム情報）の統合
* GraphQLクエリテンプレートの追加
* nginxリバースプロキシによる外部公開対応

---

### 🧾 ライセンス

ODPTデータは各事業者のライセンスに従います。
OpenTripPlannerは [LGPL v3](https://www.gnu.org/licenses/lgpl-3.0.html) で提供されています。
