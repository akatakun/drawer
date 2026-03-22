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
bin/cli review                        # 復習（FSRSによるカード選択）
bin/cli list                          # カード一覧を表示
bin/cli show <id>                     # カード詳細を表示
bin/cli create -q QUESTION -a ANSWER  # カードを作成
bin/cli update <id> [-q Q] [-a A]     # カードを更新
bin/cli delete <id>                   # カードを削除
bin/cli help [command]                # ヘルプを表示
```

### 復習

```bash
bin/cli review
```

FSRSアルゴリズムに基づいてカードを1枚選択し出題する。解答はドラッグで確認でき、y/nで回答するとFSRSのスケジュールが更新される。復習期限のカードがない場合は、dueが最も近いカードを前倒しで出題する。

ログインシェルから自動実行する場合は`.zlogin`等に追加する:

```zsh
~/path/to/drawer/bin/cli review
```

### 使用例

```bash
bin/cli create -q "日本の首都は？" -a "東京"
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

| カラム      | 型       | 説明                                     |
|-------------|----------|------------------------------------------|
| id          | integer  | 主キー                                   |
| question    | string   | 問題文                                   |
| answer      | string   | 解答                                     |
| state       | integer  | 状態（fresh/learning/review/relearning） |
| stability   | float    | 記憶の安定性                             |
| difficulty  | float    | 難度（1.0〜10.0）                        |
| reps        | integer  | 反復回数                                 |
| lapses      | integer  | 忘却回数                                 |
| due         | datetime | 次回復習日時                             |
| reviewed_at | datetime | 前回復習日時                             |
| created_at  | datetime | 作成日時                                 |
| updated_at  | datetime | 更新日時                                 |

## 開発

```bash
bin/rails db:migrate         # マイグレーション
bin/rubocop                  # 静的解析
bin/rails test               # テスト
```
