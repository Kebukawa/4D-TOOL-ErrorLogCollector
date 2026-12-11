//%attributes = {"invisible":true,"lang":"en"}
// このマシンの4Dが診断ログ・デバッグログを書き出す Logs フォルダを返す
#DECLARE()->$folder : 4D:C1709.Folder

$folder:=Folder:C1567(Get 4D folder:C485(Logs folder:K5:19; *); fk platform path:K87:2)
If (Not:C34($folder.exists))
	$folder.create()
End if 
