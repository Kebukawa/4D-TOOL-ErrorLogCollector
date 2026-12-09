//%attributes = {"invisible":true,"executedOnServer":true}
// [サーバー上で実行] 前回のセッションに、ログの回収が終わっていないエラーがあるかを返す。
// あれば、クライアントは残っているログを送り直す。
#DECLARE($sessionId : Text) -> $result : Object

ELC_ErrReset
$result:=New object("ok"; True; "needed"; False)
If (ELC_IsSessionId($sessionId))
	$result.needed:=ELC_S_HasIncomplete($sessionId)
End if
If (ELC_ErrHappened)
	$result.ok:=False
	$result.error:=ELC_ErrText
End if
