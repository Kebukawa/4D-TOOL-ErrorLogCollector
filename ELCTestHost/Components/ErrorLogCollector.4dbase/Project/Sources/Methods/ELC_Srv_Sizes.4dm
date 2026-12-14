//%attributes = {"invisible":true,"executedOnServer":true,"lang":"en"}
// [サーバー上で実行] セッションの受信フォルダで、各ログファイルをどこまで受け取ったか（バイト数）を返す
#DECLARE($sessionId : Text)->$result : Object

var $folder : 4D:C1709.Folder
var $file : 4D:C1709.File
var $name : Text

ELC_ErrReset
$result:=New object:C1471("ok"; False:C215; "error"; ""; "sizes"; New object:C1471)
If (Not:C34(ELC_IsSessionId($sessionId)))
	$result.error:="セッションIDが正しくありません"
Else 
	$folder:=ELC_S_SessionFolder($sessionId).folder("files")
	If ($folder.exists)
		For each ($file; $folder.files())
			$name:=$file.fullName
			$result.sizes[$name]:=$file.size
		End for each 
	End if 
	$result.ok:=Not:C34(ELC_ErrHappened)
	If (Not:C34($result.ok))
		$result.error:=ELC_ErrText
	End if 
End if 
