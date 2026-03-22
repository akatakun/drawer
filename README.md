# drawer

CLIファーストな間隔反復学習システム。FSRSを活用する。Railsベースの簡易UIも提供予定

## 必要環境

- Ruby 3.4+
- SQLite3

## セットアップ

依存gemのインストール、DBの準備、古いログ/tmpファイルの削除を行う

```bash
bin/setup --skip-server
```

`--skip-server`を省略すると最後に開発サーバが起動する

```bash
bin/setup
```

## CLI

RailsをロードせずActiveRecordのみで動作する軽量CLI

```bash
bin/cli <command> [options]
```

### コマンド一覧

```
bin/cli list                          # カード一覧を表示
bin/cli show <id>                     # カード詳細を表示
bin/cli create -q QUESTION -a ANSWER  # カードを作成
bin/cli update <id> [-q Q] [-a A]     # カードを更新
bin/cli delete <id>                   # カードを削除
bin/cli help [command]                # ヘルプを表示
```

### 使用例

```bash
bin/cli create -q "日本の主要都市は？" -a "東京"
bin/cli list
bin/cli update 1 -a "大阪"
bin/cli show 1
bin/cli delete 1
```

### 環境の切り替え

DB環境は`RAILS_ENV`環境変数で制御します（デフォルト: `development`）

```bash
RAILS_ENV=test bin/cli list
```

## Rails(GUI)

```bash
bin/rails server
```

## アーキテクチャ

```
bin/cli      => lib/db.rb => app/models/ （ActiveRecord のみ）
rails server =>           => app/models/ （Railsフルスタック）
```

## データモデル

### Card

| カラム     | 型       | 説明               |
|------------|----------|--------------------|
| id         | integer  | 主キー             |
| question   | string   | 問題文             |
| answer     | string   | 解答               |
| reps       | integer  | 反復回数           |
| lapses     | integer  | 忘却回数           |
| created_at | datetime | 作成日時           |
| updated_at | datetime | 更新日時           |

## 開発

```bash
bin/rails db:migrate         # マイグレーション
bin/rubocop                  # 静的解析
bin/rails test               # テスト
```
