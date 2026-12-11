//%attributes = {"invisible":true,"executedOnServer":true,"lang":"en"}
// [サーバー上で実行] セッションの、回収が終わっていないエラーすべてについて一式を完成させる
#DECLARE($sessionId : Text)->$result : Object

var $session; $item; $snap : Object
var $folders : Collection
var $name : Text

ELC_ErrReset
$result:=New object:C1471("ok"; True:C214; "error"; ""; "count"; 0)
If (Not:C34(ELC_IsSessionId($sessionId)))
	$result.ok:=False:C215
	$result.error:="セッションIDが正しくありません"
Else 
	$session:=ELC_S_ReadJSON(ELC_S_SessionFolder($sessionId).file("session.json"))
	$folders:=New collection:C1472
	If ($session.errors#Null:C1517)
		For each ($item; $session.errors)
			If (Not:C34(Bool:C1537($item.snapshotDone)))
				$folders.push(ELC_Str($item.folder))
			End if 
		End for each 
	End if 
	For each ($name; $folders)
		$snap:=ELC_S_DoSnapshot($sessionId; $name)
		If (Bool:C1537($snap.ok))
			$result.count:=$result.count+1
		Else 
			$result.ok:=False:C215
			$result.error:=ELC_Str($snap.error)
		End if 
	End for each 
End if 
