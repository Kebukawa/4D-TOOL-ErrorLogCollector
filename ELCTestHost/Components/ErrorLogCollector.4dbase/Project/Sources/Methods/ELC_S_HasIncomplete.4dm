//%attributes = {"invisible":true,"lang":"en"}
// セッションに、ログの回収が終わっていないエラーがあるかを返す
#DECLARE($sessionId : Text)->$incomplete : Boolean

var $file : 4D:C1709.File
var $session; $item : Object

$incomplete:=False:C215
$file:=ELC_S_SubFolder("sessions").folder($sessionId).file("session.json")
If ($file.exists)
	$session:=ELC_S_ReadJSON($file)
	If ($session.errors#Null:C1517)
		For each ($item; $session.errors)
			If (Not:C34(Bool:C1537($item.snapshotDone)))
				$incomplete:=True:C214
			End if 
		End for each 
	End if 
End if 
