<!-- 対象データベースにログ収集機能がインストールされているかを返す。 -->
# ELC_IsInstalled

> **非表示メソッド**: このメソッドは非表示（invisible）に設定されているので、対象データベースのエクスプローラーのコンポーネントメソッドの一覧には表示されません。テスト用の対象データベースなど、対象データベースのコードから呼ぶためのメソッドです。名前を入力すれば、メソッド実行ダイアログやコードから呼べます。

## 構文

```4d
$installed:=ELC_IsInstalled
```

| 引数 | 型 | | 説明 |
|---|---|---|---|
| 戻り値 | Boolean | ← | True: インストール済み |

## 説明

On Startup に `ELC_Install` のブロックがあり、メソッド `ELC_HostErrorHandler` があれば、インストール済みとみなして True を返します。判定はサーバー上で `ELC_Srv_IsInstalled` が行います。サーバーに接続できないなど、判定中にエラーが起きたときは False を返します。

インストール直後は、クライアントを接続し直すまでログの収集は始まりません。実際に動いているかは、`ELC_Status` の `started` で確かめてください。

## 例

テスト用の対象データベースで、ボタンの表示を切り替える:

```4d
If (ELC_IsInstalled)
	OBJECT SET TITLE(*; "btnInstall"; "アンインストール")
Else
	OBJECT SET TITLE(*; "btnInstall"; "インストール")
End if
```

## 関連

`ELC_Install`、`ELC_Uninstall`、`ELC_Status`
