//%attributes = {"invisible":true,"lang":"en"}
// このセッションの Logs フォルダのログを送り、結果を Storage.ELC に記録する
#DECLARE()->$result : Object

$result:=ELC_ShipFolder(Storage:C1525.ELC.sessionId; ELC_LogsFolder; ELC_ActiveLogNames)
$result:=ELC_Obj($result)
Use (Storage:C1525.ELC)
	Storage:C1525.ELC.lastShipAt:=ELC_Now
	Storage:C1525.ELC.lastShipError:=ELC_Str($result.error)
	Storage:C1525.ELC.shipCount:=Num:C11(Storage:C1525.ELC.shipCount)+1
	Storage:C1525.ELC.sentBytes:=Num:C11(Storage:C1525.ELC.sentBytes)+Num:C11($result.sent)
End use 
