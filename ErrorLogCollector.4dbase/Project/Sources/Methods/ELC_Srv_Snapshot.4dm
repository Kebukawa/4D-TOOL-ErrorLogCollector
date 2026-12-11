//%attributes = {"invisible":true,"executedOnServer":true,"lang":"en"}
// [サーバー上で実行] 復元済みのログを、エラーの回収フォルダにコピーして一式を完成させる
#DECLARE($sessionId : Text; $folderName : Text)->$result : Object

ELC_ErrReset
If (ELC_IsSessionId($sessionId) && ELC_IsCollectedName($folderName))
	$result:=ELC_S_DoSnapshot($sessionId; $folderName)
Else 
	$result:=New object:C1471("ok"; False:C215; "error"; "引数が正しくありません")
End if 
