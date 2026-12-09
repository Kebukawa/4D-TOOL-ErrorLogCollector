//%attributes = {"invisible":true}
// [ワーカー ELC_Worker] 定期処理。
// サーバーに状態を知らせ、管理画面での指示を反映する。デバッグログを記録中なら差分を送る。
var $status; $poll : Object
var $wasActive : Boolean

ELC_ErrReset
$wasActive:=Bool(Storage.ELC.debugActive)
$status:=New object
$status.debugActive:=$wasActive
$status.lastShipAt:=ELC_Str(Storage.ELC.lastShipAt)
$status.lastShipError:=ELC_Str(Storage.ELC.lastShipError)
$poll:=ELC_Srv_Poll(Storage.ELC.sessionId; $status)
$poll:=ELC_Obj($poll)
If (Not(ELC_ErrHappened) && Bool($poll.ok))
	ELC_ApplySettings($poll.settings)
	Case of 
		: (Bool($poll.debugTarget) && Not($wasActive))
			ELC_DebugStart
		: (Not(Bool($poll.debugTarget)) && $wasActive && Bool($poll.stopNow))
			ELC_DebugStop
	End case 
End if
If (Bool(Storage.ELC.debugActive))
	ELC_ShipCurrent
End if
