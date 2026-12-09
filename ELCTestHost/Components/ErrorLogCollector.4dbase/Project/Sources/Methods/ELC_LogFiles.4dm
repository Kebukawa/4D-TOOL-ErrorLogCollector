//%attributes = {"invisible":true}
// フォルダの中の回収対象ログファイル（4DDebugLog*.txt / 4DDiagnosticLog*.txt）を返す
#DECLARE($folder : 4D.Folder) -> $files : Collection

var $file : 4D.File

$files:=New collection
If ($folder.exists)
	For each ($file; $folder.files(fk ignore invisible))
		If (ELC_IsLogName($file.fullName))
			$files.push($file)
		End if
	End for each
End if
