//%attributes = {"shared":true}
// このクライアントでの ErrorLogCollector の状態を表示する（テストや確認用）
ELC_ErrReset
ELC_ShowText("ログ収集コンポーネントの状態"; JSON Stringify(ELC_Status; *))
