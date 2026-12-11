//%attributes = {"shared":true,"lang":"en"}
// ErrorLogCollector を開始する。ホストの On Startup から呼ぶ（ELC_Install が書き込む）。
// リモートクライアント（とスタンドアロンの4D）で、ログの記録と回収を始める。
// 起動時の処理（前回の送り残しの送信など）はここで済ませるので、終了時には何もしない。

If (Application type:C494#4D Server:K5:6)
	ELC_ErrReset
	// コンポーネント内のエラーは、すべてのプロセスで黙って記録する（ダイアログを出さない）
	ON ERR CALL:C155("ELC_ComponentErr"; ek global:K92:2)
	ELC_Client_Startup
End if 
