<!-- ログ収集を開始する。On Startup から呼ぶ（ELC_Install が自動で書き込む）。 -->
# ELC_Start

## 構文

```4d
ELC_Start
```

| 引数 | 型 | | 説明 |
|---|---|---|---|
| — | | | 引数はありません |

## 説明

このクライアントで、ログの記録とサーバーへの回収を始めます。

- 対象データベースの On Startup から呼びます。通常は `ELC_Install` が On Startup の先頭に挿入するブロックから呼ばれるので、手で書く必要はありません。
- リモートクライアントとスタンドアロンの 4D で動きます。4D Server 上で呼んだときは何もしません。
- コンポーネント内で起きたエラーを黙って記録するよう、`ON ERR CALL("ELC_ComponentErr"; ek global)` を設定します（ダイアログは出しません）。
- 前回のセッションの送り残し（`ELC_Pending`）の送信など、起動時の処理はここで済ませます。終了時には何もしません。

**注意**: 対象データベースのコードから呼んでいるため、名前と引数は変えないでください。

## 例

`ELC_Install` が On Startup に挿入するブロック:

```4d
// >>> ErrorLogCollector BEGIN（ELC_Install が挿入しました。手で編集しないでください）
ON ERR CALL("ELC_HostErrorHandler"; ek global)
ELC_Start
// <<< ErrorLogCollector END
```

## 関連

`ELC_Install`、`ELC_OnHostError`、`ELC_Status`
