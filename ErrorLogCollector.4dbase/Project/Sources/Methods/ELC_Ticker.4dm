//%attributes = {"invisible":true}
// 一定の間隔でワーカーに定期処理（ELC_W_Tick）を依頼する。
// 1秒ごとに終了を確かめるので、4Dの終了を待たせない。
var $seconds; $wait : Integer

ELC_ErrReset
Repeat
	$wait:=Num(Storage.ELC.intervalSec)
	If ($wait<10)
		$wait:=10
	End if
	$seconds:=0
	While (($seconds<$wait) && Not(Process aborted))
		DELAY PROCESS(Current process; 60)
		$seconds:=$seconds+1
	End while
	If (Not(Process aborted))
		CALL WORKER("ELC_Worker"; "ELC_W_Tick")
	End if
Until (Process aborted)
