# 4D-TOOL-ErrorLogCollector

**ログ収集コンポーネント（ErrorLogCollector）** は、4D のリモートクライアントでエラー（シンタックスエラーなど）が起きたときに、エラーの情報とクライアント側のログ（診断ログ・デバッグログ）を、サーバーの「発生日時_IP」フォルダに自動で回収するコンポーネントです。

`ON ERR CALL` でエラーを受け止めている箇所でも、代わりに [`ELC_OnErrCall`](#on-err-call-の代わりに-elc_onerrcall) を使えば、独自のエラー処理を動かしたまま、エラーを回収できます。

- 対象: 4D 20.x と 21.x（インタープリターで動くデータベース。プロジェクトデータベースとバイナリーデータベースのどちらにも対応）
- 配布: **ソースのまま**（コンパイルしない）
- 略称: ELC（メソッド名などの接頭辞 `ELC_`）

## 方針

| 項目 | 方針 |
|---|---|
| コンパイル | **しない**。ソースのまま配布する。インタープリターで動く対象データベースは、ソースのコンポーネントを使える |
| 自動アップデート | **しない**（本番環境のセキュリティのため）。更新は手作業で行う |
| 更新の通知 | **しない** |
| Web へのアクセス | **しない**。コンポーネントは Web にアクセスしない |
| 対象データベースに入れるもの | **ログ収集機能だけ**（エラー処理メソッド `ELC_HostErrorHandler` と On Startup のブロック）。管理画面のためのメソッドなどは入れない |

コンパイルして運用する対象データベースでは、ソースのコンポーネントは使えません（コンパイル版が必要になります）。現時点では、その場合には対応していません。

## 機能

| 機能 | 内容 |
|---|---|
| インストール機能 | [`ELC_Install`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_Install.md) / [`ELC_Uninstall`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_Uninstall.md)。対象データベースにログ収集機能を組み込む・取り外す |
| 管理機能（画面あり） | [`ELC_OpenAdmin`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_OpenAdmin.md)。クライアントの一覧、デバッグ対象の切り替え、回収したエラーの表示・ZIPでの保存・削除、設定 |
| ログ収集機能 | エラーの検知、4D標準に近いエラーダイアログの表示、ログの記録、サーバーへの送信と復元 |
| 区間を限ったエラー処理 | [`ELC_OnErrCall`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_OnErrCall.md)。`ON ERR CALL` の代わりに使い、エラーの回収を続けたまま、指定した区間だけ独自のエラー処理メソッドを動かす（[下の節](#on-err-call-の代わりに-elc_onerrcall)を参照） |

### ログ収集のしくみ

- **エラーが起きたとき**: 対象データベースのエラー処理メソッドがエラー情報を集め、ダイアログ（中断／続行／詳細をコピー）を表示します。裏でワーカーが、エラー情報とその時点までのログをサーバーに送ります。
- **デバッグログ**: エラーを起こしたマシンだけで記録します。そのマシンはサーバー側の一覧に登録され、次回からは起動時から記録します。解除は管理画面から手動で行います。
- **送信**: 書き込み中のログファイルを、サーバーが受け取っていない位置から読み、差分だけを送ります（約1MBずつ、圧縮、SHA-256で確認）。サーバーは同じ位置に書き足して元のファイルを復元します。重複して届いても壊れません。
- **起動時**: 前回のログを Logs フォルダの `ELC_Pending/<前回のセッションID>/` に退避します。回収が終わっていないエラーがある場合だけ送り、そのあと削除します。
- **終了時**: 何もしません（終了に時間をかけないため）。
- **クライアント側の後始末**: 自動で行います。手作業での掃除は不要です。

### サーバー側の保存先

`<対象データベースのフォルダ>/ErrorLogCollector/`

```
settings.json        設定（管理画面から変更）
clients.json         クライアントの一覧（過去に接続したクライアントを含む）
sessions/<ID>/       受信して復元中のログ（作業領域。自動で片付く）
errors/              コンポーネント内で起きたエラーの記録（調査用）
collected/20261207_143512_192-168-1-25/
    error.json       エラー情報（Last errors、Call chain、メソッド名、行番号、式など）と、クライアントの情報・環境
                     （OS・CPU・メモリ・ネットワーク・ボリューム、4Dの動作状況、言語、タイムゾーン、画面など。client.env）
    meta.json        マシン名・IP・ユーザー・受信日時・回収したファイルの一覧
    diagnostic/      診断ログ
    debug/           デバッグログ
```

## ON ERR CALL の代わりに ELC_OnErrCall

4D の `ON ERR CALL` でローカルのエラー処理を設定すると、その間に起きたエラーはログ収集コンポーネントに届かず、回収できません。ファイルの読み込みや外部との通信など、`ON ERR CALL` でエラーを受け止めている箇所は多く、そこで起きた想定外のエラーこそ調べたいことがあります。

[`ELC_OnErrCall`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_OnErrCall.md) を `ON ERR CALL` の代わりに使うと、**エラーの回収を続けたまま、プロセスの特定の区間だけ、独自のエラー処理メソッドを動かせます**。

```4d
ELC_OnErrCall("ErrorTrap")   // ここから、このプロセスでエラーが起きたら ErrorTrap を実行する
DOCUMENT TO BLOB($path; $blob)
ELC_OnErrCall("")            // 取り消す（通常のエラーダイアログに戻る）
```

- **今のエラー処理メソッドをそのまま使えます**: 区間の中のエラーでは、ダイアログを出さず、処理を中断せずに、指定したメソッドを実行します。指定したメソッドの中では `Error` や `Last errors` などを参照できるので、`ON ERR CALL` 用に書いたメソッドを書き換えずに使えます。
- **エラーは取りこぼしません**: 区間の中のエラーも、ほかのエラーと同じように、エラー情報とログをサーバーに回収します。
- **置き換えは1行ずつ**: `ON ERR CALL("ErrorTrap")` を `ELC_OnErrCall("ErrorTrap")` に、`Method called on error` を [`ELC_MethodCalledOnError`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_MethodCalledOnError.md) に置き換えます。[`ELC_Install`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_Install.md) を実行すると、`ON ERR CALL` を使っている箇所が一覧で表示されるので、置き換えの候補が分かります。
- **エラー処理メソッド自身の不具合も見逃しません**: 指定したメソッドの中でエラーが起きたときは、通常のエラーダイアログを表示して回収します。「中断」が選ばれたら、そのプロセスの指定も取り消します。

使い方と細かい動きは、[ELC_OnErrCall の説明](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_OnErrCall.md)を参照してください（今の指定を取り出す [ELC_MethodCalledOnError](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_MethodCalledOnError.md) もあります）。

**注意**: 以前の版でインストール済みの対象データベースでは、`ELC_Install` を実行し直して、エラー処理メソッド `ELC_HostErrorHandler` を作り直してください。実行し直す前に、[INSTALL.md の「インストールの前に必ず読むこと」](INSTALL.md#インストールの前に必ず読むこと共通)を読んでください。

## リポジトリの構成

```
4D-TOOL-ErrorLogCollector/
├── ErrorLogCollector.4dbase/   コンポーネント（ソース）。このフォルダをそのまま Components に置ける
├── ELCTestHost/                テスト用の対象データベース（インストール前の状態）
│   ├── Components/ErrorLogCollector.4dbase   コンポーネントのコピー（すぐに動作を確かめられるようにコミットしている）
│   └── Project/
├── Scripts/
│   ├── copy-to-testhost.sh / .bat   コンポーネントのソースを ELCTestHost/Components にコピーしてそろえる
│   └── make-release-zip.sh / .bat   リリース用の ZIP（build/4D-TOOL-ErrorLogCollector.zip）を作る
├── README.md                    概要と使い方
├── INSTALL.md                   インストール・入れ替え・取り外しの手順
├── TESTING.md                   テストの手順
├── CHANGELOG.md
└── LICENSE
```

## インストール

手順は [INSTALL.md](INSTALL.md) にまとめています。**対象データベースがプロジェクトデータベースかバイナリーデータベースかで、注意することが違います。** インストールの前に、INSTALL.md の「インストールの前に必ず読むこと」を必ず読んでください。

- [インストールの前に必ず読むこと（ELC_Install が書き換えるもの）](INSTALL.md#インストールの前に必ず読むこと共通)
- [プロジェクトデータベースへのインストール](INSTALL.md#プロジェクトデータベースへのインストール)
- [バイナリーデータベースへのインストール](INSTALL.md#バイナリーデータベースへのインストール)
- [取り外し](INSTALL.md#取り外し)・[旧版（SyntaxErrorCollector）からの移行](INSTALL.md#旧版syntaxerrorcollectorからの移行)
- [コンポーネントの入れ替え](INSTALL.md#コンポーネントの入れ替え)

管理画面は、管理用のクライアントで、メソッド実行ダイアログから [`ELC_OpenAdmin`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_OpenAdmin.md) を実行して表示します。

## テスト

テスト用の対象データベース `ELCTestHost` を使ったテストの手順は [TESTING.md](TESTING.md) にまとめています。

## 開発とリリース

変更点は [CHANGELOG.md](CHANGELOG.md) にまとめています。

### AI の使用について

このコンポーネントは、生成 AI を使って作成しています。

This component was developed with the assistance of generative AI (Claude Opus 5.5 by Anthropic).

| 項目 | 内容 |
|---|---|
| AI | Claude（Anthropic） |
| モデル | Claude Opus 5.5（モデル ID: `claude-opus-5-5`） |
| 使用した環境 | Claude アプリ（エージェント機能。ファイルの作成・編集を AI が直接行う） |
| 参照した 4D 用の知識 | Agent Skills for 4D（https://github.com/miyako/skills）。4D のコマンドの確認には、同リポジトリ v0.1.11 の検索ツール（4D 21 R5 ベータ版のドキュメントにもとづく）を、フォームの検証にはスキーマ検証ツールを使用 |
| 作成時期 | 2026年12月（バージョン 0.2.1 の時点の情報） |

- **AI が行ったこと**: 仕様の検討、コード（メソッド・フォーム）、スクリプト、ドキュメントの作成
- **人が行ったこと**: 仕様の決定、レビュー、4D（20.8）での動作確認と構文チェック

使用するモデルは今後変わることがあります。各バージョンの作成に使ったモデルは、[`CHANGELOG.md`](CHANGELOG.md) に記録します。

## ライセンス

MIT License（`LICENSE` を参照）
