//%attributes = {"invisible":true}
// このマシンでデバッグログの記録を止め、残りを送る
If (Bool(Storage.ELC.debugActive))
	SET DATABASE PARAMETER(Debug log recording; 0)
	Use (Storage.ELC)
		Storage.ELC.debugActive:=False
		Storage.ELC.debugStoppedAt:=ELC_Now
	End use
	ELC_ShipCurrent
End if
