//%attributes = {"invisible":true}
// サーバー側の共有ファイル（clients.json など）を更新するときに Use で使う共有オブジェクトを返す
#DECLARE() -> $lock : Object

If (Storage.ELC_srv=Null)
	Use (Storage)
		If (Storage.ELC_srv=Null)
			Storage.ELC_srv:=New shared object("ready"; True)
		End if
	End use
End if
$lock:=Storage.ELC_srv
