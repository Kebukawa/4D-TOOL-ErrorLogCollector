//%attributes = {"invisible":true,"lang":"en"}
// 一定の間隔でワーカーに定期処理（ELC_W_Tick）を依頼する。
// 1秒ごとに終了を確かめるので、4Dの終了を待たせない。
var $seconds; $wait : Integer

ELC_ErrReset
Repeat 
	$wait:=Num:C11(Storage:C1525.ELC.intervalSec)
	If ($wait<10)
		$wait:=10
	End if 
	$seconds:=0
	While (($seconds<$wait) && Not:C34(Process aborted:C672))
		DELAY PROCESS:C323(Current process:C322; 60)
		$seconds:=$seconds+1
	End while 
	If (Not:C34(Process aborted:C672))
		CALL WORKER:C1389("ELC_Worker"; "ELC_W_Tick")
	End if 
Until (Process aborted:C672)
