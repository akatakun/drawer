# drawer

CLIファーストな間隔反復学習システム。FSRSを活用する。Railsベースの簡易UIも提供予定

## コンセプト

Drawerは小さなDBで運用する前提のため、Cardの元となる情報（テキスト）自体は保持しない。Cardの元となるデータの取得は外部のレシピに委ね、drawer CLIを通じてCardを登録する

元情報を一切保持しないため、元情報の改変やリンク切れには対応できない。気になる方はObsidian Web Clipperなどで事前に情報をオフラインに保存しておくとよい

### Core と Recipe

**drawer (core)**: カードの管理、FSRSエンジン、CLI、永続化を担う

**recipe**: 外部情報源からデータを取得し、drawer CLIを通じてCardを登録するスクリプト

レシピはdrawer CLIをシェルコマンドとして呼ぶだけなので任意の言語・方法で実装可能

### Source / Reference / Card

情報源を識別するために、以下の3層構造を持つ:

```
 Source      --< Reference (DB)         --< Card (DB)
"wikipedia"     "ja.wikipedia.orc/..."     "東京の首都は？"
"obsidian"      "notes/memo.md"            "忘却曲線とは？"
```

**Source**
情報元の区分（辞書サービスやObsidian等）

**Reference**
個別の情報源（WebページのURLやノート等）。sourceとidentifierの複合キーでCardを一意に識別する

**Card**
問題と解答。Referenceへの紐付けは任意

## 必要環境

- Ruby 3.4+
- SQLite3

## セットアップ

### 開発

依存gemのインストール、DBの準備、古いログ/tmpファイルの削除を行う

```bash
bin/setup --skip-server
```

`--skip-server`を省略すると最後に開発サーバが起動する

```bash
bin/setup
```

### 本番

`bin/` には Rails のスクリプトも含まれるため、`~/.local/bin/` にラッパースクリプトを作成する。rbenvが `.ruby-version` を読めるようにプロジェクトディレクトリで実行する

```bash
cat <<'EOF' > ~/.local/bin/drawer
#!/bin/sh
cd /path/to/drawer && RAILS_ENV=production bin/drawer "$@"
EOF
chmod +x ~/.local/bin/drawer
```

production DBをセットアップする
```
RAILS_ENV=production bin/rails db:prepare
```

SQLiteはファイルベースなので、DBファイルはDropboxなどに置くことも可能

**注意**: 複数マシンから同時にアクセスするとデータ破損のリスクがある。Dropboxのスマートシンク対象ファイルは常にローカル保持にすること。全部自己責任で

```bash
mv /path/to/drawer/storage/production.sqlite3 ~/Dropbox/path/to/drawer/
ln -s ~/Dropbox/path/to/drawer/production.sqlite3 /path/to/drawer/storage/
```

## CLI

RailsをロードせずActiveRecordのみで動作する軽量CLI

```bash
bin/drawer <command> [options]
```

### コマンド一覧

```
bin/drawer review                    # 復習（FSRSによるカード選択）
bin/drawer find_all [-f FILTER]      # カード一覧を表示
bin/drawer find_one -f FILTER        # カード1件を取得
bin/drawer create -a ATTRS           # カードを作成
bin/drawer update -f FILTER -a ATTRS # カードを更新
bin/drawer delete -f FILTER          # カードを削除
bin/drawer forgot -f FILTER          # 忘却としてマーク
bin/drawer help [command]            # ヘルプを表示
```

`-f` (filter) と `-a` (attrs) はJSON形式で指定する。

### 復習

```bash
bin/drawer review
```

FSRSアルゴリズムに基づいてカードを1枚選択し出題する。解答はドラッグで確認でき、y/nで回答するとFSRSのスケジュールが更新される。復習期限のカードがない場合は、dueが最も近いカードを前倒しで出題する。

ログインシェルから自動実行する場合は`.zlogin`等に追加する（PATHを通す設定が前提）:

```zsh
# Claude Code(Bash)からの呼び出し時は実行しない
if [[ -z "$CLAUDECODE" ]]; then
  drawer review
fi
```

### 使用例

```bash
bin/drawer create -a '{"question":"日本の首都は？","answer":"東京"}'
bin/drawer find_all
bin/drawer find_one -f '{"id":1}'
bin/drawer update -f '{"id":1}' -a '{"answer":"大阪"}'
bin/drawer delete -f '{"id":1}'
bin/drawer forgot -f '{"id":1}'
```

### 環境の切り替え

DB環境は`RAILS_ENV`環境変数で制御する（デフォルト: `development`）

```bash
RAILS_ENV=test bin/drawer find_all
```

## Rails(GUI)

```bash
bin/rails server
```

## アーキテクチャ

```
bin/drawer    => lib/db.rb  => app/models/（ActiveRecord Only）
rails server  =>            => app/models/（Rails）
```

## データモデル

### Reference

| カラム     | 型       | 説明                                          |
|------------|----------|-----------------------------------------------|
| id         | integer  | 主キー                                        |
| source     | string   | ソース名（例: "wikipedia", "obsidian"）       |
| identifier | string   | 一意識別子（例: URL, ファイルパス）           |
| title      | string   | タイトル                                      |
| created_at | datetime | 作成日時                                      |
| updated_at | datetime | 更新日時                                      |

source + identifier の複合ユニーク制約あり

### Card

| カラム       | 型       | 説明                                     |
|--------------|----------|------------------------------------------|
| id           | integer  | 主キー                                   |
| external_id  | string   | 外部識別子（任意、ユニーク）             |
| reference_id | integer  | Reference外部キー（任意）                |
| question     | string   | 問題文                                   |
| answer       | string   | 解答文                                   |
| state        | integer  | 状態（fresh/learning/review/relearning） |
| stability    | float    | 記憶の安定性                             |
| difficulty   | float    | 難度（1.0〜10.0）                        |
| reps         | integer  | 反復回数                                 |
| lapses       | integer  | 忘却回数                                 |
| due          | datetime | 次回復習日時                             |
| last_review  | datetime | 前回復習日時                             |
| created_at   | datetime | 作成日時                                 |
| updated_at   | datetime | 更新日時                                 |

## 開発

```bash
bin/rails db:migrate # マイグレーション
bin/rubocop          # 静的解析
bin/rails test       # テスト
```
