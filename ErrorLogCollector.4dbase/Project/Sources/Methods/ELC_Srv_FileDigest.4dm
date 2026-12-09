//%attributes = {"invisible":true,"executedOnServer":true}
// [サーバー上で実行] 復元したログファイル全体の SHA-256 を返す（ファイルがなければ空文字）
#DECLARE($sessionId : Text; $name : Text) -> $digest : Text

var $file : 4D.File
var $content : Blob

ELC_ErrReset
$digest:=""
If (ELC_IsSessionId($sessionId) && ELC_IsLogName($name))
	$file:=ELC_S_SessionFolder($sessionId).folder("files").file($name)
	If ($file.exists)
		$content:=$file.getContent()
		$digest:=Generate digest($content; SHA256 digest)
	End if
End if
If (ELC_ErrHappened)
	$digest:=""
End if
