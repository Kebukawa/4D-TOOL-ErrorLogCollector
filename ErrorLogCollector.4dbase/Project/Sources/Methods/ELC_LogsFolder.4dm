//%attributes = {"invisible":true}
// このマシンの4Dが診断ログ・デバッグログを書き出す Logs フォルダを返す
#DECLARE() -> $folder : 4D.Folder

$folder:=Folder(Get 4D folder(Logs folder; *); fk platform path)
If (Not($folder.exists))
	$folder.create()
End if
