//%attributes = {"invisible":true}
// セッションの受信フォルダにある復元済みのログを、エラーごとの回収フォルダにコピーする
#DECLARE($sessionId : Text; $folderName : Text) -> $result : Object

var $source; $dest; $debug; $diag : 4D.Folder
var $file : 4D.File
var $metaFile : 4D.File
var $meta; $session; $item : Object
var $copied : Collection
var $lock : Object

$result:=New object("ok"; False; "error"; "")
$dest:=ELC_S_SubFolder("collected").folder($folderName)
If (Not($dest.exists))
	$result.error:="回収フォルダがありません: "+$folderName
Else
	$source:=ELC_S_SessionFolder($sessionId).folder("files")
	$debug:=$dest.folder("debug")
	$diag:=$dest.folder("diagnostic")
	$copied:=New collection
	If ($source.exists)
		For each ($file; $source.files())
			If (Position("4DDebugLog"; $file.fullName)=1)
				If (Not($debug.exists))
					$debug.create()
				End if
				$file.copyTo($debug; $file.fullName; fk overwrite)
			Else
				If (Not($diag.exists))
					$diag.create()
				End if
				$file.copyTo($diag; $file.fullName; fk overwrite)
			End if
			$copied.push(New object("name"; $file.fullName; "size"; $file.size))
		End for each
	End if
	
	$metaFile:=$dest.file("meta.json")
	$meta:=ELC_S_ReadJSON($metaFile)
	$meta.snapshotDone:=True
	$meta.snapshotAt:=ELC_Now
	$meta.files:=$copied
	ELC_S_WriteJSON($metaFile; $meta)
	
	$lock:=ELC_S_Lock
	Use ($lock)
		$session:=ELC_S_ReadJSON(ELC_S_SessionFolder($sessionId).file("session.json"))
		If ($session.errors#Null)
			For each ($item; $session.errors)
				If (ELC_Str($item.folder)=$folderName)
					$item.snapshotDone:=True
				End if
			End for each
		End if
		ELC_S_WriteJSON(ELC_S_SessionFolder($sessionId).file("session.json"); $session)
	End use
	$result.ok:=Not(ELC_ErrHappened)
	If (Not($result.ok))
		$result.error:=ELC_ErrText
	End if
End if
