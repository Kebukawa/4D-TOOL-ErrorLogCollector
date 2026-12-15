# AGENTS.md

このリポジトリで作業するエージェント向けの指示です。仕様と使い方は [README.md](README.md)、インストールの手順は [INSTALL.md](INSTALL.md)、テストの手順は [TESTING.md](TESTING.md)、開発のルールとリリースの手順は `DEVELOPMENT.md`（公開リポジトリには含めず、開発者の手元にだけある）を参照してください。

## git の操作

- **コミットは常に利用者が手作業で行う。** エージェントは `git commit`、`git push`、`git tag` を実行しないこと。
- 作業ツリーやインデックスを書き換える操作（`git add`、`git reset`、`git checkout`、`git stash`、`git merge`、`git rebase` など）もしない。変更はファイルの編集だけで行い、作業ツリーに残しておく。
- 作業が終わったら、変更したファイルと変更の要点を利用者に伝える。`git status` や `git diff` で確かめるのはかまわない。

## 4D のコードを書くとき

- 4D 用の Agent Skills（https://github.com/miyako/skills の `4d-skills`）を使うこと。
  - コマンドや構文の確認: `4dlang`（4d-language-classic / 4d-language-oop）
  - フォーム: `4dform`（スキーマ検証、check_object_methods.py などのチェック）
  - メソッドの属性: `4dmethods`、プロジェクトの構成: `4dproject`
- コードは **4D 20.x で動く書き方** にする。20 R 以降の機能（`Session info`、form class、`{}`/`[]` リテラル、`Try`、三項演算子、宣言と同時の代入など）は使わない。
- コマンドの番号（`:Cxxx`）は推測で書かない。
- **コマンドのトークン**（`:Cxxx`。定数の `:Kxx:yy` も同じ）について。トークンがないと、20 R7 以降で名前が変わったコマンドを 4D 21.x が解決できず、「プロジェクトメソッドが見つかりません」(-10508) になる（例: `Get process activity` → `Process activity`）。
  - 既存のコードにあるトークンは、消したり書き換えたりしない。メソッドを書き直すときも残す。
  - 新しく書くコマンドにトークンを付けるのは 4D に任せる（4D 20.x で開いて保存し直す）。番号をエージェントが推測で書かない。リポジトリ内に同じコマンドのトークン付きの記述があれば、そこから写すのはかまわない。
  - メソッドを作成・変更したら、作業の終わりに `Scripts/check-tokens.sh`（Windows は `.bat`）を実行する。トークンのないコマンドが見つかったら、そのメソッドを「4D 20.x で開いて保存し直す必要があるメソッド」として利用者に伝える。
  - 20 R7 以降で名前が変わったコマンドを見つけたら、`Scripts/renamed-commands.txt` に旧名と新名を追記する。

## 用語

- **ログ収集コンポーネント**（ErrorLogCollector、略称 ELC）: このリポジトリのコンポーネント。
- **対象データベース**: ログ収集コンポーネントを組み込むデータベース。4D のメソッドでシンタックスエラーなどを起こしていて、エラーはサーバー側ではなくリモート接続されたクライアント側で発生している。
- **テスト用の対象データベース**: `ELCTestHost`。

## 方針（決定事項）

- 対象は 4D 20.x と 21.x。コンポーネントは **コンパイルせず、ソースのまま** 配布する。
- **自動アップデートはしない**。管理画面での更新の通知もしない。
- コンポーネントは **Web にアクセスしない**。
- 対象データベースにインストールするのは **ログ収集機能だけ**（`ELC_HostErrorHandler` と On Startup のブロック）。管理機能はコンポーネントに収録し、対象データベースからコンポーネントの公開メソッド `ELC_OpenAdmin` を実行して使う。
- コンポーネントの編集は 4D 20.x で行う。コマンドは番号付き（トークン付き）で保存する方針。
- 終了時には何もしない（終了に時間をかけない）。起動時の処理には時間がかかってもよい。
- 回収は間引かない（重複は許容、欠損は不可）。

## 機能と主なメソッド

- **インストール機能**: `ELC_Install`、`ELC_Uninstall`、`ELC_StripBlock`、`ELC_IsInstalled`
- **管理機能（画面あり）**: `ELC_OpenAdmin`、`ELC_AdminProcess`、`ELC_Admin_*`、フォーム `ELC_Admin`、サーバー側の `ELC_Srv_Admin*`
- **ログ収集機能**:
  - クライアント側: `ELC_Start`、`ELC_Client_Startup`、`ELC_OnHostError`、`ELC_OnErrCall` / `ELC_MethodCalledOnError` / `ELC_TrapBegin` / `ELC_TrapEnd` / `ELC_TrapVars`（区間を限ったエラー処理）、`ELC_ShowErrorDialog`（フォーム `ELC_ErrorDialog`）、`ELC_Ticker`、`ELC_W_*`、`ELC_Ship*`、`ELC_Debug*`
  - サーバー側（「サーバー上で実行」）: `ELC_Srv_Hello`、`ELC_Srv_Poll`、`ELC_Srv_Sizes`、`ELC_Srv_PutChunk`、`ELC_Srv_FileDigest`、`ELC_Srv_RegisterError`、`ELC_Srv_Snapshot`、`ELC_Srv_PendingNeeded`、`ELC_Srv_Finalize`、`ELC_S_*`
- **共通部品**: `ELC_ErrReset` などのエラー処理、`ELC_Now` などの小さな関数、`ELC_ShowText`（フォーム `ELC_TextView`）、`ELC_Status` / `ELC_ShowStatus`

対象データベースから呼ばれる公開メソッド（`ELC_Start`、`ELC_OnHostError`、`ELC_TrapBegin`、`ELC_TrapEnd`、`ELC_OnErrCall`、`ELC_MethodCalledOnError`）の名前と引数は変えないこと。インストール済みの対象データベースのコードが、これらを呼んでいるため。

## 変更の記録

- 変更を行ったら、[`CHANGELOG.md`](CHANGELOG.md) の **いちばん新しい節**（先頭の節）に記録すること（コード、フォーム、スクリプト、ドキュメントの変更を含む）。
  - コンパイル・ビルドができなくなる不具合の修正は、共有メソッドかどうかに関わらず必ず記録する。項目に「ビルドできなかった」ことを明記し、エラーの内容（メソッド名と 4D のエラーメッセージ）を書く。
- メソッドを作成・更新したら、対応するメソッドのドキュメント（[`ErrorLogCollector.4dbase/Project/Documentation/Methods/`](ErrorLogCollector.4dbase/Project/Documentation/Methods/) の `<メソッド名>.md`）も作成・更新すること。既存のドキュメントの書式（先頭のコメント、構文、引数の表、説明、例、関連）に合わせる。
  - ドキュメントが必要なのは、共有メソッド（属性が `"shared":true`）だけ。共有されていない内部メソッドのドキュメントは不要。
- バージョン番号を上げるときは、`ELC_Version`、[`CHANGELOG.md`](CHANGELOG.md) の節、Git のタグをそろえる（手元の `DEVELOPMENT.md` を参照）。

## 実装上の注意

- 型付きの Object 変数は、Null でも `Value type` が `Is object` を返す。Null かどうかは `=Null` で判定する。
- JSON に日時を書くときは ISO 形式を使わない（`JSON Parse` が日付型に変換するため）。`ELC_Now` の形式（`yyyy/MM/dd HH:mm:ss`）を使う。
- コンポーネント内のエラーは `ELC_ComponentErr` が黙って記録する。サーバー側では `ErrorLogCollector/errors/` にも書き出す。

## テスト用の対象データベース（ELCTestHost）

- 起動時にテスト用ダイアログ（フォーム `TEST_Panel`）を表示する。
- ボタン: インストール／アンインストール（`ELC_IsInstalled` で切り替え）、Logs フォルダの表示（`SHOW ON DISK`）、管理画面の表示（`ELC_OpenAdmin`）、エラーを起こすメソッドの呼び出し。
- リポジトリには **インストール前の状態** で保存する。`ELC_HostErrorHandler.4dm` や On Startup のブロックをコミットしないこと。
- `ELCTestHost/Components/ErrorLogCollector.4dbase` にコンポーネントのコピーを置き、**コミットする**（利用者がすぐに動作を確かめられるように）。4D 20.x でも 21.x でも、このコピーが読み込まれる。
- コンポーネントのソースを直したら、`Scripts/copy-to-testhost` でコピーをそろえ、ソースとコピーを一緒にコミットできる状態にしておくこと（コミットは利用者が行う。「git の操作」を参照）。
