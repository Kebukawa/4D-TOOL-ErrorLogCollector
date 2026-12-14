//%attributes = {"invisible":true,"lang":"en"}
// このマシンでデバッグログの記録を止め、残りを送る
If (Bool:C1537(Storage:C1525.ELC.debugActive))
	SET DATABASE PARAMETER:C642(Debug log recording:K37:34; 0)
	Use (Storage:C1525.ELC)
		Storage:C1525.ELC.debugActive:=False:C215
		Storage:C1525.ELC.debugStoppedAt:=ELC_Now
	End use 
	ELC_ShipCurrent
End if 
