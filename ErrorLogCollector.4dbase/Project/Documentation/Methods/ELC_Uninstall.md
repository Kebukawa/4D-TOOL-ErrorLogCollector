<!-- 対象データベースからログ収集機能を取り外す（On Startup のブロックを取り除く）。 -->
# ELC_Uninstall

## 構文

```4d
ELC_Uninstall
$report:=ELC_Uninstall
```

| 引数 | 型 | | 説明 |
|---|---|---|---|
| 戻り値 | Text | ← | 結果の報告（画面に表示するものと同じ文面） |

## 説明

`ELC_Install` が On Startup に挿入したブロックを取り除きます。コードの書き換えはサーバー上で `ELC_Srv_UninstallCode` が行います。

- 次回の起動からは、開始処理（`ELC_Start`）もエラー処理の設定も行われません。
- 再起動するまでは、エラーダイアログとログの回収はこれまでどおり動きます。
- メソッド `ELC_HostErrorHandler` とコンポーネントは削除しません。再起動したあと、手で削除してください。

4D Server 以外で実行したときは、結果をウィンドウに表示します。

## 例

```4d
var $report : Text
$report:=ELC_Uninstall
```

## 関連

`ELC_Install`、`ELC_IsInstalled`
