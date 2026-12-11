<!-- このプロセスで ELC_OnErrCall により指定されているメソッド名を返す。 -->
# ELC_MethodCalledOnError

## 構文

```4d
$method:=ELC_MethodCalledOnError
```

| 引数 | 型 | | 説明 |
|---|---|---|---|
| 戻り値 | Text | ← | このプロセスで `ELC_OnErrCall` により指定されているメソッド名（指定がなければ `""`） |

## 説明

4D の `Method called on error` に当たります。指定を退避して、あとで `ELC_OnErrCall` で戻すときに使います。

指定したメソッドの中のエラーで「中断」が選ばれると、指定は取り消されるので、`""` が返ります。

## 例

```4d
var $previous : Text
$previous:=ELC_MethodCalledOnError
ELC_OnErrCall("ErrorTrap")
// ...
ELC_OnErrCall($previous)
```

## 関連

`ELC_OnErrCall`
