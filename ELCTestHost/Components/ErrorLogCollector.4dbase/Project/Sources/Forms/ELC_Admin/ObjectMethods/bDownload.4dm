var $name; $path : Text
var $zip : Blob
var $file : 4D.File

If (Form.curCollected=Null)
	ALERT("回収したエラーの一覧からフォルダを選んでください。")
Else
	$name:=ELC_Str(Form.curCollected.folder)
	$path:=Select folder("ZIPファイルの保存先を選んでください")
	If ((OK=1) & ($path#""))
		ELC_ErrReset
		$zip:=ELC_Srv_AdminZip($name)
		If (ELC_ErrHappened | (BLOB size($zip)=0))
			ALERT("ZIPファイルを作れませんでした。"+Char(Carriage return)+ELC_ErrText)
		Else
			$file:=Folder($path; fk platform path).file($name+".zip")
			$file.setContent($zip)
			ALERT("保存しました: "+$file.platformPath)
		End if
	End if
End if
