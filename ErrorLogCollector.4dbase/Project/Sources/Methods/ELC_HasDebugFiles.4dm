//%attributes = {"invisible":true}
// フォルダにデバッグログのファイルがあるかを返す
#DECLARE($folder : 4D.Folder) -> $has : Boolean

var $file : 4D.File

$has:=False
For each ($file; ELC_LogFiles($folder))
	If (Position("4DDebugLog"; $file.fullName)=1)
		$has:=True
	End if
End for each
