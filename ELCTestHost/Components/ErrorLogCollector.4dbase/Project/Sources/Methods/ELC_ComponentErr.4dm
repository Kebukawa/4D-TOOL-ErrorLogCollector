//%attributes = {"invisible":true}
// コンポーネント内で起きたエラーを記録する（ダイアログは出さない）。
// 呼び出し側は ELC_ErrHappened で確認する。ELC_ErrText は、ELC_ErrReset のあとに起きたエラーをすべて返す。
// サーバー上（とスタンドアロン）では、調査用に保存先の errors フォルダにも書き出す。

ELC_errFlag:=True
ELC_lastErr:=New object("code"; Error; "method"; Error method; "line"; Error line; "formula"; Error formula; "errors"; Last errors; "callChain"; Call chain)
// このプロセスで ELC_ErrReset がまだ呼ばれていないこともあるので、未定義かどうかを先に確かめる
If (Undefined(ELC_errList))
	ELC_errList:=New collection
End if
If (ELC_errList=Null)
	ELC_errList:=New collection
End if
ELC_errList.push(ELC_lastErr)
If (Application type#4D Remote mode)
	ELC_S_LogError(ELC_lastErr)
End if
