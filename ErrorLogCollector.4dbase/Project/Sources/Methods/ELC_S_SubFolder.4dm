//%attributes = {"invisible":true}
// 保存先フォルダの中のサブフォルダを返す（なければ作る）
#DECLARE($name : Text) -> $folder : 4D.Folder

$folder:=ELC_S_Root.folder($name)
If (Not($folder.exists))
	$folder.create()
End if
