<!-- このクライアントでのログ収集の状態をオブジェクトで返す（テストや確認用）。 -->
# ELC_Status

## 構文

```4d
$status:=ELC_Status
```

| 引数 | 型 | | 説明 |
|---|---|---|---|
| 戻り値 | Object | ← | このクライアントでの状態 |

## 説明

実行したマシンでの、ログ収集コンポーネントの状態を返します。テストや確認に使います。

戻り値には、`Storage.ELC` のコピー（ログ収集が始まっていれば、`started`、`startedAt`、`sessionId`、`errorCount`、`lastError`、`debugActive` など）に加えて、次のプロパティが入ります。

| プロパティ | 型 | 内容 |
|---|---|---|
| diagnosticLogRecording | Integer | `Get database parameter(Diagnostic log recording)` |
| debugLogRecording | Integer | `Get database parameter(Debug log recording)` |
| circularLogLimitation | Integer | `Get database parameter(Circular log limitation)` |
| componentErrorHandler | Text | `Method called on error(ek global)` |
| logsFolder | Text | Logs フォルダのパス（プラットフォーム形式） |
| localLogFiles | Collection | Logs フォルダにある回収対象のログファイル（「名前 (サイズ bytes)」） |
| activeLogFiles | Collection | 書き込み中のログファイルの名前 |
| pendingBatches | Collection | `ELC_Pending` に退避した、前回以前のセッションのフォルダ名 |

ログ収集が始まっていない場合（4D Server 上、インストール前、接続し直す前など）は、`Storage.ELC` の内容は入りません。

## 例

```4d
var $status : Object
$status:=ELC_Status
If (Bool($status.started))
	// このクライアントでログ収集が動いている
End if
```

## 関連

`ELC_ShowStatus`、`ELC_IsInstalled`
