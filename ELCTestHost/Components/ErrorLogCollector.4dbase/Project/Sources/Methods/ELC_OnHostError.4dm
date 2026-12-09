//%attributes = {"invisible":true,"shared":true}
// ホストのエラー処理メソッド（ELC_HostErrorHandler）から呼ばれる。
// エラー情報をワーカーに渡して回収を依頼し、4D標準に近いエラーダイアログを表示する。
// 戻り値が True なら、呼び出し側は ABORT で処理を中断する。
#DECLARE($info : Object) -> $abort : Boolean

var $full : Object
var $key; $name : Text
var $state; $time : Integer

ELC_ErrReset
$abort:=True
$key:=String(Current process)

// 同じプロセスで処理中にもう一度呼ばれたときは何もしない（再帰を防ぐ）
If (Storage.ELC_handling=Null)
	Use (Storage)
		If (Storage.ELC_handling=Null)
			Storage.ELC_handling:=New shared object
		End if
	End use
End if
If (Not(Bool(Storage.ELC_handling[$key])))
	Use (Storage.ELC_handling)
		Storage.ELC_handling[$key]:=True
	End use
	
	$full:=OB Copy($info)
	PROCESS PROPERTIES(Current process; $name; $state; $time)
	$full.processNumber:=Current process
	$full.processName:=$name
	$full.clientTime:=ELC_Now
	$full.client:=ELC_ClientInfo
	If (Storage.ELC#Null)
		$full.sessionId:=ELC_Str(Storage.ELC.sessionId)
		If (Bool(Storage.ELC.started))
			CALL WORKER("ELC_Worker"; "ELC_W_Error"; $full)
		End if
	End if
	
	$abort:=ELC_ShowErrorDialog($full)
	
	Use (Storage.ELC_handling)
		Storage.ELC_handling[$key]:=False
	End use
End if
