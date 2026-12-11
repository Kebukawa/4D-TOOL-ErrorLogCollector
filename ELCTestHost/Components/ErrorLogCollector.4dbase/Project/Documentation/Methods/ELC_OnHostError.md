<!-- エラー情報を回収に回し、エラーダイアログを表示する。True が返ったら ABORT する。 -->
# ELC_OnHostError

> **非表示メソッド**: このメソッドは非表示（invisible）に設定されているので、対象データベースのエクスプローラーのコンポーネントメソッドの一覧には表示されません。対象データベースのエラー処理メソッド `ELC_HostErrorHandler` から呼ぶためのメソッドです。名前を入力すれば、メソッド実行ダイアログやコードから呼べます。

## 構文

```4d
$abort:=ELC_OnHostError($info)
```

| 引数 | 型 | | 説明 |
|---|---|---|---|
| $info | Object | → | エラーの情報（下表） |
| 戻り値 | Boolean | ← | True: 呼び出し側は `ABORT` で処理を中断する／False: 処理を続ける |

`$info` のプロパティ（`ELC_HostErrorHandler` が設定します）:

| プロパティ | 型 | 内容 |
|---|---|---|
| handlerVersion | Integer | `ELC_HostErrorHandler` の版。2 以上なら `ELC_OnErrCall` に対応している |
| errorCode | Integer | `Error` |
| errorMethod | Text | `Error method` |
| errorLine | Integer | `Error line` |
| errorFormula | Text | `Error formula` |
| errors | Collection | `Last errors` |
| callChain | Collection | `Call chain` |

## 説明

対象データベースのエラー処理メソッド `ELC_HostErrorHandler`（`ELC_Install` が作成）から呼ばれます。

1. `$info` のコピーに、プロセス番号・プロセス名・クライアントの時刻・クライアント情報（ユーザー、マシン名、4D のバージョン、環境（OS・ハードウェア、4D の動作状況、言語、タイムゾーン、画面、メモリなど）など）・セッション ID を加えます。これが error.json になります。
2. ログ収集が始まっていれば（`ELC_Start` 済み）、ワーカー `ELC_Worker` にエラー情報を渡して、エラー情報とその時点までのログをサーバーへ送らせます。
3. 4D 標準に近いエラーダイアログ（中断／続行／詳細をコピー）を表示し、選ばれたボタンに応じて戻り値を返します。
   - `ELC_OnErrCall` でメソッドが指定されている区間では、ダイアログを表示せずに False を返します（`handlerVersion` が 2 以上のときだけ）。指定されたメソッドは `ELC_HostErrorHandler` が実行します。
   - 指定されたメソッドを実行中のエラーは、区間の外として扱い、ダイアログを表示します。
4. 戻り値が True（中断）になるときは、このプロセスの `ELC_OnErrCall` の指定と、指定されたメソッドを実行中の目印を消します。

同じプロセスで処理中にもう一度呼ばれた場合（ダイアログ表示中のエラーなど）は、何もせずに True を返します。

**注意**: 対象データベースのコードから呼んでいるため、名前と引数は変えないでください。通常、このメソッドを直接呼ぶ必要はありません。

## 例

`ELC_Install` が作成する `ELC_HostErrorHandler`:

```4d
var $info : Object
var $abort : Boolean
var $trap : Text

$info:=New object
$info.handlerVersion:=2
$info.errorCode:=Error
$info.errorMethod:=Error method
$info.errorLine:=Error line
$info.errorFormula:=Error formula
$info.errors:=Last errors
$info.callChain:=Call chain
$abort:=ELC_OnHostError($info)

// ELC_OnErrCall で指定されたメソッドを実行する（そのメソッドの中のエラーでは、もう一度実行しない）
$trap:=ELC_TrapBegin
If ($trap#"")
	Error:=$info.errorCode  // ON ERR CALL のメソッドと同じように Error を参照できるようにする
	EXECUTE METHOD($trap)
	ELC_TrapEnd
End if

If ($abort)
	ABORT
End if
```

## 関連

`ELC_Start`、`ELC_Install`、`ELC_OnErrCall`
