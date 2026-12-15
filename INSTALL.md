# インストールと入れ替え

ログ収集コンポーネント（ErrorLogCollector）を対象データベースに組み込む・入れ替える・取り外す手順です。概要と使い方は [README.md](README.md) を参照してください。

**対象データベースの形式によって、注意することが違います。** 先に形式を確かめてから、該当する節を読んでください。

| 形式 | 見分け方 | 読む節 |
|---|---|---|
| プロジェクトデータベース | `Project` フォルダの中に `.4DProject` ファイルがある | [プロジェクトデータベースへのインストール](#プロジェクトデータベースへのインストール) |
| バイナリーデータベース | ストラクチャーファイル（`.4DB`）を開いて使っている | [バイナリーデータベースへのインストール](#バイナリーデータベースへのインストール) |

どちらの形式でも、対象データベースは **インタープリターで動いている** 必要があります（コンパイルして運用するデータベースには対応していません）。

## インストールの前に必ず読むこと（共通）

### ELC_Install が書き換えるもの

[`ELC_Install`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_Install.md) は、対象データベースの次の2か所を書き換えます。

| 書き換える場所 | 書き換え方 |
|---|---|
| メソッド `ELC_HostErrorHandler` | **中身を確かめずに、丸ごと作り直します。** |
| On Startup データベースメソッド | `// >>> ErrorLogCollector BEGIN` の行から `// <<< ErrorLogCollector END` の行までを取り除き、新しい内容を **先頭に** 入れ直します。ブロックの外のコードはそのまま残します。 |

On Server Startup など、ほかのメソッドは書き換えません。

### 書き換えで失われるもの・起きること

- **`ELC_HostErrorHandler` に手を加えていると、その変更は消えます。** このメソッドは編集しないでください。
- **On Startup のブロックの中（BEGIN〜END の間）に書き足したコードは、何も知らせずに消えます。** 独自のコードは、必ずブロックの外（END の行より後ろ）に書いてください。
- **BEGIN の行は残っているのに END の行を消したり書き換えたりしていると、BEGIN より後ろが最後までブロックとみなされ、On Startup の残りがすべて消えます。** 目印の2行は編集しないでください。
- On Startup の改行コードは CR にそろえられます（動きは変わりません）。

### ON ERR CALL を使っている場合

- ログ収集コンポーネントは、On Startup のブロックで `ON ERR CALL("ELC_HostErrorHandler"; ek global)` を設定します。**ブロックより後ろで 4D の `ON ERR CALL(…; ek global)` を実行すると、この設定が置き換わり、エラーが回収されなくなります。** `ELC_OnErrCall` に置き換えてください（[README の「ON ERR CALL の代わりに ELC_OnErrCall」](README.md#on-err-call-の代わりに-elc_onerrcall)を参照）。
- `ELC_Install` は、`ON ERR CALL` を使っている箇所（コメントアウトした箇所を除く）を一覧で表示します。置き換えの候補として確かめてください。

### 前の版でインストールしたことがある場合

`ELC_Install` を実行し直す前に、On Startup と `ELC_HostErrorHandler` に手を加えていないかを確かめてください。手を加えていたら、その内容を控えてから実行し、必要なものをブロックの外に書き直します。

## プロジェクトデータベースへのインストール

### 4D 20.x

1. GitHub のリリースから `4D-TOOL-ErrorLogCollector.zip` をダウンロードして展開します（またはリポジトリの `ErrorLogCollector.4dbase` を使います）。
2. `ErrorLogCollector.4dbase` フォルダを、対象データベースの `Components` フォルダ（`Project` フォルダと同じ階層）に置き、4D Server を再起動します。
3. 対象データベースをインタープリターで開き、メソッド実行ダイアログから [`ELC_Install`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_Install.md) を実行します。リモートクライアントから実行してもかまいません（コードの書き換えはサーバー上で行います）。
   - メソッド `ELC_HostErrorHandler` が作られます。
   - On Startup の先頭に、目印のコメントで囲んだ数行が挿入されます（何度実行しても重複しません）。
   - 対象データベースのコードで `ON ERR CALL` を使っている箇所が一覧で表示されます。
4. クライアントを接続し直すと、そのクライアントでログの記録と回収が始まります。
   - 4D Server の再起動が必要なのは、コンポーネントを新しく置いたときと、入れ替えたときです（手順2で再起動していれば、インストール後の再起動は不要です）。
   - リモートクライアントには、サーバーからコンポーネントが自動で配られます。

### 4D 21.x

20.x と同じく `Components` フォルダに置く方法をおすすめします。

`dependencies.json` で GitHub から読み込むこともできますが、その場合は 4D 自身が GitHub にアクセスします。使う場合は、バージョンを固定し（例 `"version": "0.2.0"`）、プロジェクトの依存関係の設定で「自動アップデート」をオフにしてください。

### プロジェクトデータベースで注意すること

- 書き換えは、サーバー上の `Project/Sources/Methods/ELC_HostErrorHandler.4dm` と `Project/Sources/DatabaseMethods/onStartup.4dm` に対して行われます。**ソース管理（Git など）を使っていれば、実行前にコミットしておくと、書き換わった内容を差分で確かめられ、元にも戻せます。**
- リモートクライアントのコードエディタは、接続したときに受け取ったプロジェクトを表示します。インストールで書き換わった On Startup は、接続し直すまで古い内容で表示されます。

## バイナリーデータベースへのインストール

### 手順

1. **ストラクチャーファイル（`.4DB`）と、同じフォルダにある `.4DIndy` ファイルを、まとめてバックアップします**（下の「注意すること」を参照）。4D Server を終了してからコピーしてください。
2. GitHub のリリースから `4D-TOOL-ErrorLogCollector.zip` をダウンロードして展開します（またはリポジトリの `ErrorLogCollector.4dbase` を使います）。
3. `ErrorLogCollector.4dbase` フォルダを、対象データベースの `Components` フォルダ（ストラクチャーファイル `.4DB` と同じ階層。なければ作ります）に置き、4D Server を起動します。
4. **On Startup と `ELC_HostErrorHandler` をメソッドエディターで開いている人がいないことを確かめます。** 4D Server に複数の開発者が接続している場合は、全員に閉じてもらってください。
5. 対象データベースをインタープリターで開き、メソッド実行ダイアログから [`ELC_Install`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_Install.md) を実行します。リモートの 4D から実行してもかまいません（コードの書き換えはサーバー上で行います）。
   - 結果はプロジェクトデータベースの場合と同じです（`ELC_HostErrorHandler` の作成、On Startup へのブロックの挿入、`ON ERR CALL` を使っている箇所の一覧）。
6. On Startup と `ELC_HostErrorHandler` をメソッドエディターで開き、ブロックが先頭に1つだけあること、ブロックの外の独自のコードが残っていることを確かめます。
7. クライアントを接続し直すと、そのクライアントでログの記録と回収が始まります。

21.x でも同じ手順です（`Components` フォルダに置いてください）。

### バイナリーデータベースで注意すること

- **書き換えは、ストラクチャーファイル（`.4DB`）の中に直接行われます。** プロジェクトデータベースのようにファイルの差分で確かめたり、ファイル単位で元に戻したりはできません。**元に戻せるのはバックアップからだけです。** 手順1のバックアップを必ず取ってください。
- 書き換わった内容は、4D のメソッドエディターで開いて確かめるしかありません。実行前に、On Startup と `ELC_HostErrorHandler` の全文をメソッドエディターからコピーして控えておくと、実行後と見比べられます。
- メソッドエディターで開いている（編集中の）メソッドを書き換えると、書き換えに失敗したり、編集中の内容と食い違ったりするおそれがあります。手順4のとおり、実行前に閉じてください。
- 「[書き換えで失われるもの・起きること](#書き換えで失われるもの起きること)」は、バイナリーデータベースでも同じです。消えたコードはバックアップからしか戻せないので、特に注意してください。

## 管理画面

管理用のクライアントで、メソッド実行ダイアログから [`ELC_OpenAdmin`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_OpenAdmin.md) を実行します。対象データベースに管理用のメソッドやメニューを追加する必要はありません。

## 取り外し

1. [`ELC_Uninstall`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_Uninstall.md) を実行します。On Startup からブロックが取り除かれます（ブロックの外のコードは残ります）。
2. 4D Server を再起動します。
3. メソッド `ELC_HostErrorHandler` を削除します（バイナリーデータベースではエクスプローラーから削除します）。
4. `Components` フォルダから `ErrorLogCollector.4dbase` を取り除き、4D Server を再起動します。

バイナリーデータベースでは、`ELC_Uninstall` の前にもストラクチャーファイルのバックアップを取ってください。

## 旧版（SyntaxErrorCollector）からの移行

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

### 手順

1. リポジトリの [CHANGELOG.md](CHANGELOG.md) で変更点を確かめます。**「[`ELC_Install`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_Install.md) を実行し直す」と書かれた変更があれば、手順6が必要です。** 今の版のバージョン番号は、メソッド実行ダイアログから [`ELC_Version`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_Version.md) を実行すると分かります。
2. 4D Server を終了します（クライアントもすべて切断されます）。
3. **バイナリーデータベースでは、ここでストラクチャーファイル（`.4DB`）と `.4DIndy` をバックアップします。** プロジェクトデータベースでソース管理を使っている場合は、ここでコミットしておきます。
4. 対象データベースの `Components` フォルダにある `ErrorLogCollector.4dbase` を、`Components` の**外**に移して残しておきます（元に戻すときに使います）。`Components` の中に名前を変えて残すと、同じコンポーネントが2つ読み込まれてしまうので避けてください。
5. 新しい `ErrorLogCollector.4dbase` フォルダを `Components` に置き、4D Server を起動します。
   - コンポーネントは起動時に読み込まれるので、入れ替えたあとは必ず再起動が必要です。
   - リモートクライアントには、接続したときにサーバーから新しいコンポーネントが配られます。クライアント側で入れ替える作業はありません。
6. （必要なときだけ）対象データベースをインタープリターで開いた状態で、メソッド実行ダイアログから `ELC_Install` を実行します。
   - 実行する前に、「[インストールの前に必ず読むこと](#インストールの前に必ず読むこと共通)」を読み直してください。
   - `ELC_HostErrorHandler` が新しい版の内容で作り直されます。On Startup のブロックは重複しません。
7. クライアントを接続し直し、`ELC_Version` で新しいバージョン番号が返ることと、管理画面（[`ELC_OpenAdmin`](ErrorLogCollector.4dbase/Project/Documentation/Methods/ELC_OpenAdmin.md)）で回収が続いていることを確かめます。

4D 21.x で `dependencies.json` で読み込んでいる場合は、手順4・5の代わりに、固定しているバージョン（例 `"version": "0.2.0"`）を新しい版に書き換えてから、4D Server を再起動します。

### 元に戻す

4D Server を終了し、`Components` の `ErrorLogCollector.4dbase` を手順4で残しておいた古い版に戻してから、起動します。手順6で `ELC_Install` を実行していた場合は、古い版でももう一度 `ELC_Install` を実行して、`ELC_HostErrorHandler` を古い版の内容に戻してください（バイナリーデータベースでは、手順3のバックアップに戻してもかまいません）。
