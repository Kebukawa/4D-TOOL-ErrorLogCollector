//%attributes = {"invisible":true}
// セッションごとの受信フォルダを返す（なければ作る）
#DECLARE($sessionId : Text) -> $folder : 4D.Folder

$folder:=ELC_S_SubFolder("sessions").folder($sessionId)
If (Not($folder.exists))
	$folder.create()
End if
