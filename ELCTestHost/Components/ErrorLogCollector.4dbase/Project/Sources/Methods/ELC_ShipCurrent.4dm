//%attributes = {"invisible":true}
// このセッションの Logs フォルダのログを送り、結果を Storage.ELC に記録する
#DECLARE() -> $result : Object

$result:=ELC_ShipFolder(Storage.ELC.sessionId; ELC_LogsFolder; ELC_ActiveLogNames)
$result:=ELC_Obj($result)
Use (Storage.ELC)
	Storage.ELC.lastShipAt:=ELC_Now
	Storage.ELC.lastShipError:=ELC_Str($result.error)
	Storage.ELC.shipCount:=Num(Storage.ELC.shipCount)+1
	Storage.ELC.sentBytes:=Num(Storage.ELC.sentBytes)+Num($result.sent)
End use
