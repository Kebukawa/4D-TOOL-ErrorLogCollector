//%attributes = {"invisible":true,"lang":"en"}
// [ワーカー ELC_Worker] 定期処理。
// サーバーに状態を知らせ、管理画面での指示を反映する。デバッグログを記録中なら差分を送る。
var $status; $poll : Object
var $wasActive : Boolean

ELC_ErrReset
$wasActive:=Bool:C1537(Storage:C1525.ELC.debugActive)
$status:=New object:C1471
$status.debugActive:=$wasActive
$status.lastShipAt:=ELC_Str(Storage:C1525.ELC.lastShipAt)
$status.lastShipError:=ELC_Str(Storage:C1525.ELC.lastShipError)
$poll:=ELC_Srv_Poll(Storage:C1525.ELC.sessionId; $status)
$poll:=ELC_Obj($poll)
If (Not:C34(ELC_ErrHappened) && Bool:C1537($poll.ok))
	ELC_ApplySettings($poll.settings)
	Case of 
		: (Bool:C1537($poll.debugTarget) && Not:C34($wasActive))
			ELC_DebugStart
		: (Not:C34(Bool:C1537($poll.debugTarget)) && $wasActive && Bool:C1537($poll.stopNow))
			ELC_DebugStop
	End case 
End if 
If (Bool:C1537(Storage:C1525.ELC.debugActive))
	ELC_ShipCurrent
End if 
