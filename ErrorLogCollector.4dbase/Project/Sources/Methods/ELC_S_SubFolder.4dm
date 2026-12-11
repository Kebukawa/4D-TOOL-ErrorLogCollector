//%attributes = {"invisible":true,"lang":"en"}
// 保存先フォルダの中のサブフォルダを返す（なければ作る）
#DECLARE($name : Text)->$folder : 4D:C1709.Folder

$folder:=ELC_S_Root.folder($name)
If (Not:C34($folder.exists))
	$folder.create()
End if 
