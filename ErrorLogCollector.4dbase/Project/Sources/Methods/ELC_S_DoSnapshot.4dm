//%attributes = {"invisible":true,"lang":"en"}
// セッションの受信フォルダにある復元済みのログを、エラーごとの回収フォルダにコピーする
#DECLARE($sessionId : Text; $folderName : Text)->$result : Object

var $source; $dest; $debug; $diag : 4D:C1709.Folder
var $file : 4D:C1709.File
var $metaFile : 4D:C1709.File
var $meta; $session; $item : Object
var $copied : Collection
var $lock : Object

$result:=New object:C1471("ok"; False:C215; "error"; "")
$dest:=ELC_S_SubFolder("collected").folder($folderName)
If (Not:C34($dest.exists))
	$result.error:="回収フォルダがありません: "+$folderName
Else 
	$source:=ELC_S_SessionFolder($sessionId).folder("files")
	$debug:=$dest.folder("debug")
	$diag:=$dest.folder("diagnostic")
	$copied:=New collection:C1472
	If ($source.exists)
		For each ($file; $source.files())
			If (Position:C15("4DDebugLog"; $file.fullName)=1)
				If (Not:C34($debug.exists))
					$debug.create()
				End if 
				$file.copyTo($debug; $file.fullName; fk overwrite:K87:5)
			Else 
				If (Not:C34($diag.exists))
					$diag.create()
				End if 
				$file.copyTo($diag; $file.fullName; fk overwrite:K87:5)
			End if 
			$copied.push(New object:C1471("name"; $file.fullName; "size"; $file.size))
		End for each 
	End if 
	
	$metaFile:=$dest.file("meta.json")
	$meta:=ELC_S_ReadJSON($metaFile)
	$meta.snapshotDone:=True:C214
	$meta.snapshotAt:=ELC_Now
	$meta.files:=$copied
	ELC_S_WriteJSON($metaFile; $meta)
	
	$lock:=ELC_S_Lock
	Use ($lock)
		$session:=ELC_S_ReadJSON(ELC_S_SessionFolder($sessionId).file("session.json"))
		If ($session.errors#Null:C1517)
			For each ($item; $session.errors)
				If (ELC_Str($item.folder)=$folderName)
					$item.snapshotDone:=True:C214
				End if 
			End for each 
		End if 
		ELC_S_WriteJSON(ELC_S_SessionFolder($sessionId).file("session.json"); $session)
	End use 
	$result.ok:=Not:C34(ELC_ErrHappened)
	If (Not:C34($result.ok))
		$result.error:=ELC_ErrText
	End if 
End if 
