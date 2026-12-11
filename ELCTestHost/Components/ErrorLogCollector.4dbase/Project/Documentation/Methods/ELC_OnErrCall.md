<!-- ON ERR CALL の代わりに使う。このプロセスの指定した区間だけ、エラー時に指定したメソッドを実行する。 -->
# ELC_OnErrCall

## 構文

```4d
ELC_OnErrCall($method)
```

| 引数 | 型 | | 説明 |
|---|---|---|---|
| $method | Text | → | エラー時に実行する、対象データベースのプロジェクトメソッドの名前。`""` で指定を取り消す |

## 説明

4D の `ON ERR CALL` の代わりに使います。このプロセスで、この呼び出しから `ELC_OnErrCall("")` までの区間にエラーが起きると、`$method` で指定したメソッドを実行します。

`ON ERR CALL` でローカルのエラー処理を設定すると、その間のエラーはログ収集コンポーネントに届きません。`ELC_OnErrCall` なら、エラーの回収を続けたまま、指定したメソッドを動かせます。

- **区間の中のエラー**: エラーダイアログは表示せず、処理を中断せずに、指定したメソッドを実行します。エラーの情報とログは、区間の外のエラーと同じように回収します（回収したエラーの詳細に、実行したメソッドの名前を記録します）。
- **指定したメソッドの中では**、`ON ERR CALL` のメソッドと同じように `Error`、`Error method`、`Error line`、`Last errors` などを参照できます。
- **指定したメソッドの中でエラーが起きたとき**: 通常のエラーダイアログを表示します（指定したメソッドをもう一度実行することはしません）。
  - 「続行」: 指定したメソッドの残りから処理を続けます。
  - 「中断」: 処理を中断し、このプロセスの `ELC_OnErrCall` の指定も取り消します（区間の終わりの `ELC_OnErrCall("")` まで戻らないため）。
- 指定はプロセスごとです。ほかのプロセスには影響しません。プロセスが終わると消えます。
- `ELC_OnErrCall` を呼ぶたびに、指定したメソッドを実行中かどうかの目印も消します。
- 指定したメソッドが存在しないときは、実行しようとした時点でエラーになり、通常のエラーダイアログが表示されます。
- 今の指定は `ELC_MethodCalledOnError` で取り出せます。

**条件**: 対象データベースのメソッド `ELC_HostErrorHandler` が、この機能に対応した版であること（`ELC_Install` を実行し直すと作り直されます）。古い `ELC_HostErrorHandler` のままでは、区間の中のエラーでも通常のエラーダイアログが表示され、指定したメソッドは実行されません。

## 処理の流れ

### 登場するもの

| 名前 | どこにあるか | 役割 |
|---|---|---|
| 対象データベースのコード | 対象データベース | `ELC_OnErrCall` で区間を指定する |
| `ELC_HostErrorHandler` | 対象データベース | `ELC_Install` が作るエラー処理メソッド。`ON ERR CALL("ELC_HostErrorHandler"; ek global)` で設定され、エラーのたびに 4D から呼ばれる |
| コンポーネント | ErrorLogCollector | `ELC_OnHostError`（回収の依頼とダイアログ）、`ELC_TrapBegin` / `ELC_TrapEnd`（実行中の目印）。`ELC_OnErrCall` の指定はコンポーネントのプロセス変数に記録する |
| `ErrorTrap`（`$method` で指定したメソッド） | **対象データベース** | エラー時に実行したい独自のエラー処理メソッド |
| ワーカー・サーバー | ErrorLogCollector | エラー情報とログをサーバーに回収する |

`$method` に指定するのは、**対象データベースのプロジェクトメソッド**です。コンポーネントは名前を覚えておくだけで、実際に `EXECUTE METHOD` で実行するのは、対象データベースの `ELC_HostErrorHandler` です。そのため、指定するメソッドに「コンポーネントとホストデータベース間で共有」の属性を付ける必要はありません。

どの場合も、エラーが起きると 4D はまず `ELC_HostErrorHandler` を呼びます。違うのは、コンポーネントが返す内容だけです。

### 1. ELC_OnErrCall を使わない場合（通常のエラー処理）

ダイアログを表示し、選ばれたボタンに応じて中断するか続けます。

```mermaid
sequenceDiagram
  participant C as 対象DBのコード
  participant H as ELC_HostErrorHandler（対象DB）
  participant E as コンポーネント
  participant W as ワーカー・サーバー
  C->>H: エラー発生（4D が呼ぶ）
  H->>E: ELC_OnHostError($info)
  E-)W: 回収を依頼（CALL WORKER）
  Note over E: エラーダイアログを表示
  E-->>H: $abort
  H->>E: ELC_TrapBegin
  E-->>H: ""（指定なし）
  alt 中断
    H->>C: ABORT（処理を中断）
  else 続行
    H-->>C: エラーの次から続ける
  end
```

### 2. ELC_OnErrCall の区間の中でエラーが起きた場合

コンポーネントはダイアログを出さずに False を返します。`ELC_HostErrorHandler` が目印を立てて `ErrorTrap` を実行し、目印を消してから元のコードに戻ります。回収は 1 と同じように行います。

```mermaid
sequenceDiagram
  participant C as 対象DBのコード
  participant H as ELC_HostErrorHandler（対象DB）
  participant E as コンポーネント
  participant T as ErrorTrap（対象DB）
  participant W as ワーカー・サーバー
  C->>E: ELC_OnErrCall("ErrorTrap")
  Note over E: 指定を記録（プロセス変数）
  C->>H: 区間の中でエラー発生
  H->>E: ELC_OnHostError($info)
  E-)W: 回収を依頼
  Note over E: ダイアログは出さない
  E-->>H: False
  H->>E: ELC_TrapBegin
  E-->>H: "ErrorTrap"（目印を立てる）
  H->>T: EXECUTE METHOD（Error を戻してから）
  T-->>H: 終了
  H->>E: ELC_TrapEnd（目印を消す）
  H-->>C: エラーの次から続ける
  C->>E: ELC_OnErrCall("")（指定を取り消す）
```

### 3. ErrorTrap の中でエラーが起きた場合

`ELC_HostErrorHandler` がもう一度呼ばれます。目印が立っているので区間の外として扱い、通常のダイアログを表示します（`ErrorTrap` はもう一度実行しません）。「中断」のときは、`ABORT` で `ELC_TrapEnd` や `ELC_OnErrCall("")` まで戻らないため、コンポーネントがその前に指定と目印を消します。

```mermaid
sequenceDiagram
  participant C as 対象DBのコード
  participant H as ELC_HostErrorHandler（1回目）
  participant T as ErrorTrap（対象DB）
  participant H2 as ELC_HostErrorHandler（2回目）
  participant E as コンポーネント
  Note over C,E: 2 の流れで、目印を立てて ErrorTrap を実行中
  H->>T: EXECUTE METHOD
  T->>H2: ErrorTrap の中でエラー発生
  H2->>E: ELC_OnHostError($info)
  Note over E: 目印あり → 区間の外として扱う<br/>回収を依頼し、ダイアログを表示
  alt 中断
    Note over E: 指定と目印を消す
    E-->>H2: True
    H2->>E: ELC_TrapBegin
    E-->>H2: ""（指定なし）
    H2->>C: ABORT（ErrorTrap も元のコードも中断）
  else 続行
    E-->>H2: False
    H2->>E: ELC_TrapBegin
    E-->>H2: ""（実行中なので目印に触れない）
    H2-->>T: ErrorTrap の続きを実行
    T-->>H: 終了
    H->>E: ELC_TrapEnd（目印を消す）
    H-->>C: 元のエラーの次から続ける
  end
```

### まとめ

- `ELC_HostErrorHandler` の流れは、`ELC_OnErrCall` を使っても使わなくても同じです。違うのは、`ELC_OnHostError` の戻り値（ダイアログを出すかどうか）と、`ELC_TrapBegin` が名前を返すかどうかだけです。
- 区間の中でも外でも、エラーは同じように回収されます。
- `ErrorTrap` の中のエラーで `ErrorTrap` が繰り返し実行されることはありません。
- 「中断」のあとに、指定や目印が残ることはありません。

## 例

```4d
ELC_OnErrCall("ErrorTrap")
DOCUMENT TO BLOB($path; $blob)
ELC_OnErrCall("")
```

指定を退避して戻す:

```4d
var $previous : Text
$previous:=ELC_MethodCalledOnError
ELC_OnErrCall("ErrorTrap")
// ...
ELC_OnErrCall($previous)
```

## 関連

`ELC_MethodCalledOnError`、`ELC_Install`、`ELC_OnHostError`
