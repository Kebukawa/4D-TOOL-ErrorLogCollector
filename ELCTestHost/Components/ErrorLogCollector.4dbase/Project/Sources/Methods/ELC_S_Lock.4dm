//%attributes = {"invisible":true,"lang":"en"}
// サーバー側の共有ファイル（clients.json など）を更新するときに Use で使う共有オブジェクトを返す
#DECLARE()->$lock : Object

If (Storage:C1525.ELC_srv=Null:C1517)
	Use (Storage:C1525)
		If (Storage:C1525.ELC_srv=Null:C1517)
			Storage:C1525.ELC_srv:=New shared object:C1526("ready"; True:C214)
		End if 
	End use 
End if 
$lock:=Storage:C1525.ELC_srv
