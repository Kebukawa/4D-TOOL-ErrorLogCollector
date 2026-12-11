# 4D-TOOL-ErrorLogCollector

**ログ収集コンポーネント（ErrorLogCollector）** は、4D のリモートクライアントでエラー（シンタックスエラーなど）が起きたときに、エラーの情報とクライアント側のログ（診断ログ・デバッグログ）を、サーバーの「発生日時_IP」フォルダに自動で回収するコンポーネントです。

`ON ERR CALL` でエラーを受け止めている箇所でも、代わりに [`ELC_OnErrCall`](#on-err-call-の代わりに-elc_onerrcall) を使えば、独自のエラー処理を動かしたまま、エラーを回収できます。

- 対象: 4D 20.x と 21.x（インタープリターで動くデータベース）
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

**注意**: 以前の版でインストール済みの対象データベースでは、`ELC_Install` を実行し直して、エラー処理メソッド `ELC_HostErrorHandler` を作り直してください。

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
├── DEVELOPMENT.md               開発のルールとリリースの手順
├── CHANGELOG.md
└── LICENSE
```

## 対象データベースへのインストール

### 4D 20.x

1. GitHub のリリースから `4D-TOOL-ErrorLogCollector.zip` をダウンロードして展開します（またはリポジトリの `ErrorLogCollector.4dbase` を使います）。
2. `ErrorLogCollector.4dbase` フォルダを、対象データベースの `Components` フォルダ（`Project` フォルダと同じ階層）に置きます。
3. 対象データベースをインタープリターで開き、メソッド実行ダイアログから [`ELC_Install`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_Install.md) を実行します。リモートクライアントから実行してもかまいません（コードの書き換えはサーバー上で行います）。
   - メソッド `ELC_HostErrorHandler` が作られます。
   - On Startup の先頭に、目印のコメントで囲んだ数行が挿入されます（何度実行しても重複しません）。
   - 対象データベースのコードで `ON ERR CALL` を使っている箇所が一覧で表示されます。そこでローカルのエラー処理が有効な間は、エラーはこのコンポーネントに届きません（[`ELC_OnErrCall`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_OnErrCall.md) への置き換えを検討してください。[「ON ERR CALL の代わりに ELC_OnErrCall」](#on-err-call-の代わりに-elc_onerrcall)を参照）。
4. クライアントを接続し直すと、そのクライアントでログの記録と回収が始まります。
   - 4D Server の再起動が必要なのは、コンポーネントを新しく置いたときと、入れ替えたときです（手順2のあとに再起動していれば、インストール後の再起動は不要です）。
   - リモートクライアントには、サーバーからコンポーネントが自動で配られます。
   - リモートクライアントのコードエディタは、接続したときに受け取ったプロジェクトを表示します。インストールで書き換わった On Startup は、接続し直すまで古い内容で表示されます。

### 4D 21.x

20.x と同じく `Components` フォルダに置く方法をおすすめします。

`dependencies.json` で GitHub から読み込むこともできますが、その場合は 4D 自身が GitHub にアクセスします。使う場合は、バージョンを固定し（例 `"version": "0.2.0"`）、プロジェクトの依存関係の設定で「自動アップデート」をオフにしてください。

### 管理画面

管理用のクライアントで、メソッド実行ダイアログから [`ELC_OpenAdmin`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_OpenAdmin.md) を実行します。対象データベースに管理用のメソッドやメニューを追加する必要はありません。

### 取り外し

[`ELC_Uninstall`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_Uninstall.md) を実行し、再起動してから、メソッド `ELC_HostErrorHandler` とコンポーネントを削除します。

### 旧版（SyntaxErrorCollector）からの移行

- `ELC_Install` は、旧版が On Startup に挿入したブロックも取り除きます。
- 旧版のメソッド `SEC_HostErrorHandler` は自動では消せないので、手で削除してください（インストール時に知らせます）。
- 旧版のコンポーネント `SyntaxErrorCollector.4dbase` は、`Components` から取り除いてください。
- クライアントの Logs フォルダに残った旧版の作業ファイル（`SEC_Pending`、`SEC_session.txt`）は、起動時に自動で片付けます。
- サーバー側の旧版の保存先 `SyntaxErrorCollector/` は引き継ぎません。必要なら手で保管してください。

## コンポーネントの入れ替え

新しい版のコンポーネントに入れ替える手順です。自動アップデートはしないので、手作業で行います。

### 入れ替えても引き継がれるもの

- サーバー側の保存先 `<対象データベースのフォルダ>/ErrorLogCollector/`（設定、クライアントの一覧、回収したログ）は、コンポーネントの外にあるので、そのまま引き継がれます。
- 対象データベースのメソッド `ELC_HostErrorHandler` と、On Startup に挿入したブロックも残ります。

### 4D 20.x

1. 新しい版の `4D-TOOL-ErrorLogCollector.zip` を展開し、ZIP の中の `CHANGELOG.md` で変更点を確かめます（リポジトリの[最新の変更履歴](CHANGELOG.md)でも確かめられます）。**「[`ELC_Install`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_Install.md) を実行し直す」と書かれた変更があれば、手順5が必要です。** 今の版のバージョン番号は、メソッド実行ダイアログから [`ELC_Version`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_Version.md) を実行すると分かります。
2. 4D Server を終了します（クライアントもすべて切断されます）。
3. 対象データベースの `Components` フォルダにある `ErrorLogCollector.4dbase` を、`Components` の**外**に移して残しておきます（元に戻すときに使います）。`Components` の中に名前を変えて残すと、同じコンポーネントが2つ読み込まれてしまうので避けてください。
4. 新しい `ErrorLogCollector.4dbase` フォルダを `Components` に置き、4D Server を起動します。
   - コンポーネントは起動時に読み込まれるので、入れ替えたあとは必ず再起動が必要です。
   - リモートクライアントには、接続したときにサーバーから新しいコンポーネントが配られます。クライアント側で入れ替える作業はありません。
5. （必要なときだけ）対象データベースをインタープリターで開いた状態で、メソッド実行ダイアログから `ELC_Install` を実行します。
   - `ELC_HostErrorHandler` が新しい版の内容で作り直されます。On Startup のブロックは重複しません。
   - 実行し直すべきか迷ったときは、実行してかまいません（何度実行しても結果は同じです）。
6. クライアントを接続し直し、`ELC_Version` で新しいバージョン番号が返ることと、管理画面（[`ELC_OpenAdmin`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_OpenAdmin.md)）で回収が続いていることを確かめます。

### 4D 21.x

- `Components` フォルダに置いている場合は、20.x と同じ手順です。
- `dependencies.json` で読み込んでいる場合は、固定しているバージョン（例 `"version": "0.2.0"`）を新しい版に書き換えてから、4D Server を再起動します。手順1と手順5は 20.x と同じです。

### 元に戻す

4D Server を終了し、`Components` の `ErrorLogCollector.4dbase` を手順3で残しておいた古い版に戻してから、起動します。手順5で `ELC_Install` を実行していた場合は、古い版でももう一度 `ELC_Install` を実行して、`ELC_HostErrorHandler` を古い版の内容に戻してください。

## テストの手順

テスト用の対象データベース `ELCTestHost` には、`Components` にコンポーネントが入った状態で保存してあります（インストールメソッドは未実行）。4D 20.x でも 21.x でも、そのまま開けばすぐに試せます。

1. `ELCTestHost/Project/ELCTestHost.4DProject` を 4D Server（またはスタンドアロンの4D）で開きます。起動するとテスト用ダイアログが表示されます。
2. テスト用ダイアログの「インストール」を押し、クライアントを接続し直します（スタンドアロンの4Dなら再起動します）。
3. ダイアログのボタンでエラーを起こし、管理画面で回収されたことを確かめます。

テスト用ダイアログには、インストール／アンインストール、Logs フォルダの表示、管理画面の表示、エラーを起こすボタンがあります。

テストが終わったら、インストールで変わったファイル（`ELCTestHost/Project/Sources/Methods/ELC_HostErrorHandler.4dm` と On Startup）はコミットせず、元に戻してください。

確認すること:

| 確かめること | 方法 |
|---|---|
| エラーが回収されるか | 「未定義のインタープロセス変数を参照する」を押し、管理画面と `ELCTestHost/ErrorLogCollector/collected/` を見る |
| IP が取れるか | クライアント/サーバーで実行し、回収フォルダ名の末尾と管理画面の IP を見る |
| 間引きしないか | 「同じエラーを3回続けて起こす」で、回収フォルダが3つできるか |
| ローカルのエラー処理がある場所では届かないか | 「ローカルのエラー処理の中でエラー」で、回収フォルダが増えないか |
| [ELC_OnErrCall](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_OnErrCall.md) の区間の中のエラー | 「区間の中でエラー」で、ダイアログが出ずに処理が続き、表示された実行回数が 1、回収フォルダが1つ増えるか |
| ELC_OnErrCall で指定したメソッドの中のエラー | 「指定したメソッドの中でエラー」で、ダイアログが1回だけ出るか。「続行」で処理が続くか。「中断」のあとに「区間の中でエラー」を押して、指定が残っている旨の表示が出ず、実行回数が 1 になるか |
| デバッグログが 10MB で分割され、すべて送られるか | デバッグ対象のマシンで「デバッグログを大量に出す」を数回実行する |
| 終了に時間がかからないか | デバッグ対象のマシンで、送信中に4Dを終了する |

## 開発とリリース

開発のルールとリリースの手順は [DEVELOPMENT.md](DEVELOPMENT.md) にまとめています。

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
