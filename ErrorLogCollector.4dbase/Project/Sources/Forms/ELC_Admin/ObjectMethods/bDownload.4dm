var $name; $path : Text
var $zip : Blob
var $file : 4D:C1709.File

// 行を選んでいないときはボタンが無効になっている
If (Form:C1466.curCollected#Null:C1517)
	$name:=ELC_Str(Form:C1466.curCollected.folder)
	$path:=Select folder:C670("ZIPファイルの保存先を選んでください")
	If ((OK=1) & ($path#""))
		ELC_ErrReset
		$zip:=ELC_Srv_AdminZip($name)
		If (ELC_ErrHappened | (BLOB size:C605($zip)=0))
			ALERT:C41("ZIPファイルを作れませんでした。"+Char:C90(Carriage return:K15:38)+ELC_ErrText)
		Else 
			$file:=Folder:C1567($path; fk platform path:K87:2).file($name+".zip")
			$file.setContent($zip)
			ALERT:C41("保存しました: "+$file.platformPath)
		End if 
	End if 
End if 
