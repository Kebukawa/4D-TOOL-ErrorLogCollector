//%attributes = {"invisible":true,"lang":"en"}
// フォルダの中の回収対象ログファイル（4DDebugLog*.txt / 4DDiagnosticLog*.txt）を返す
#DECLARE($folder : 4D:C1709.Folder)->$files : Collection

var $file : 4D:C1709.File

$files:=New collection:C1472
If ($folder.exists)
	For each ($file; $folder.files(fk ignore invisible:K87:22))
		If (ELC_IsLogName($file.fullName))
			$files.push($file)
		End if 
	End for each 
End if 
