//%attributes = {"invisible":true,"lang":"en"}
// フォルダにデバッグログのファイルがあるかを返す
#DECLARE($folder : 4D:C1709.Folder)->$has : Boolean

var $file : 4D:C1709.File

$has:=False:C215
For each ($file; ELC_LogFiles($folder))
	If (Position:C15("4DDebugLog"; $file.fullName)=1)
		$has:=True:C214
	End if 
End for each 
