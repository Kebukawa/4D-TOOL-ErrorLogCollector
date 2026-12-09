//%attributes = {"invisible":true,"executedOnServer":true}
// [サーバー上で実行] セッションの受信フォルダで、各ログファイルをどこまで受け取ったか（バイト数）を返す
#DECLARE($sessionId : Text) -> $result : Object

var $folder : 4D.Folder
var $file : 4D.File
var $name : Text

ELC_ErrReset
$result:=New object("ok"; False; "error"; ""; "sizes"; New object)
If (Not(ELC_IsSessionId($sessionId)))
	$result.error:="セッションIDが正しくありません"
Else
	$folder:=ELC_S_SessionFolder($sessionId).folder("files")
	If ($folder.exists)
		For each ($file; $folder.files())
			$name:=$file.fullName
			$result.sizes[$name]:=$file.size
		End for each
	End if
	$result.ok:=Not(ELC_ErrHappened)
	If (Not($result.ok))
		$result.error:=ELC_ErrText
	End if
End if
