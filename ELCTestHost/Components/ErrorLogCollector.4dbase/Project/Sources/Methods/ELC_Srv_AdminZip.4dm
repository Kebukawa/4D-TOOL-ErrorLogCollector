//%attributes = {"invisible":true,"executedOnServer":true,"lang":"en"}
// [サーバー上で実行] 回収フォルダを ZIP にして返す（失敗したときは空の BLOB）
#DECLARE($name : Text)->$zip : Blob

var $folder; $tmp : 4D:C1709.Folder
var $file : 4D:C1709.File
var $status : Object

ELC_ErrReset
SET BLOB SIZE:C606($zip; 0)
If (ELC_S_AdminAllowed && ELC_IsCollectedName($name))
	$folder:=ELC_S_SubFolder("collected").folder($name)
	If ($folder.exists)
		$tmp:=ELC_S_SubFolder("tmp")
		$file:=$tmp.file(Generate UUID:C1066+".zip")
		$status:=ZIP Create archive:C1640($folder; $file)
		If (Bool:C1537($status.success))
			$zip:=$file.getContent()
		End if 
		If ($file.exists)
			$file.delete()
		End if 
	End if 
End if 
If (ELC_ErrHappened)
	SET BLOB SIZE:C606($zip; 0)
End if 
