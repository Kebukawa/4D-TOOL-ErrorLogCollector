//%attributes = {"shared":true,"lang":"en"}
// このクライアントでの ErrorLogCollector の状態を表示する（テストや確認用）
ELC_ErrReset
ELC_ShowText("ログ収集コンポーネントの状態"; JSON Stringify:C1217(ELC_Status; *))
