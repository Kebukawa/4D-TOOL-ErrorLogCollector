//%attributes = {"invisible":true,"executedOnServer":true,"lang":"en"}
// [サーバー上で実行] 回収フォルダの error.json / meta.json の内容を返す
#DECLARE($folderName : Text; $fileName : Text)->$text : Text

var $file : 4D:C1709.File

ELC_ErrReset
$text:=""
If (ELC_S_AdminAllowed && ELC_IsCollectedName($folderName) && (($fileName="error.json") | ($fileName="meta.json")))
	$file:=ELC_S_SubFolder("collected").folder($folderName).file($fileName)
	If ($file.exists)
		$text:=$file.getText()
	End if 
End if 
