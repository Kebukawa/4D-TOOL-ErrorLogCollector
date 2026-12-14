//%attributes = {"invisible":true,"lang":"en"}
// セッションごとの受信フォルダを返す（なければ作る）
#DECLARE($sessionId : Text)->$folder : 4D:C1709.Folder

$folder:=ELC_S_SubFolder("sessions").folder($sessionId)
If (Not:C34($folder.exists))
	$folder.create()
End if 
