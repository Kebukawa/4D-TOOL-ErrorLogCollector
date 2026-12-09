//%attributes = {"shared":true}
// ErrorLogCollector を開始する。ホストの On Startup から呼ぶ（ELC_Install が書き込む）。
// リモートクライアント（とスタンドアロンの4D）で、ログの記録と回収を始める。
// 起動時の処理（前回の送り残しの送信など）はここで済ませるので、終了時には何もしない。

If (Application type#4D Server)
	ELC_ErrReset
	// コンポーネント内のエラーは、すべてのプロセスで黙って記録する（ダイアログを出さない）
	ON ERR CALL("ELC_ComponentErr"; ek global)
	ELC_Client_Startup
End if
