//%attributes = {"invisible":true}
// セッションに、ログの回収が終わっていないエラーがあるかを返す
#DECLARE($sessionId : Text) -> $incomplete : Boolean

var $file : 4D.File
var $session; $item : Object

$incomplete:=False
$file:=ELC_S_SubFolder("sessions").folder($sessionId).file("session.json")
If ($file.exists)
	$session:=ELC_S_ReadJSON($file)
	If ($session.errors#Null)
		For each ($item; $session.errors)
			If (Not(Bool($item.snapshotDone)))
				$incomplete:=True
			End if
		End for each
	End if
End if
