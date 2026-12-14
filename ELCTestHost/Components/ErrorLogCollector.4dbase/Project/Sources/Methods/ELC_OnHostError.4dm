//%attributes = {"invisible":true,"shared":true,"lang":"en"}
// ホストのエラー処理メソッド（ELC_HostErrorHandler）から呼ばれる。
// エラー情報をワーカーに渡して回収を依頼し、4D標準に近いエラーダイアログを表示する。
// 戻り値が True なら、呼び出し側は ABORT で処理を中断する。
// ELC_OnErrCall でメソッドが指定されている区間では、ダイアログを出さずに False を返す
// （指定されたメソッドは、呼び出し側の ELC_HostErrorHandler が実行する）。
// 「中断」になるときは、ELC_OnErrCall の指定と、指定されたメソッドを実行中の目印を消す
// （ABORT すると、区間の終わりの ELC_OnErrCall("") や ELC_TrapEnd まで戻らないため）。
#DECLARE($info : Object)->$abort : Boolean

var $full : Object
var $key; $name : Text
var $state; $time : Integer
var $trapped : Boolean

ELC_ErrReset
$abort:=True:C214
$key:=String:C10(Current process:C322)

// ELC_OnErrCall の区間の中か（指定されたメソッドを実行中のエラーは、区間の外として扱う）
// 指定されたメソッドを実行できるのは新しい ELC_HostErrorHandler だけなので、handlerVersion も確かめる
ELC_TrapVars
$trapped:=(ELC_trapMethod#"") & Not:C34(ELC_inTrap) & (Num:C11($info.handlerVersion)>=2)

// 同じプロセスで処理中にもう一度呼ばれたときは何もしない（再帰を防ぐ）
If (Storage:C1525.ELC_handling=Null:C1517)
	Use (Storage:C1525)
		If (Storage:C1525.ELC_handling=Null:C1517)
			Storage:C1525.ELC_handling:=New shared object:C1526
		End if 
	End use 
End if 
If (Not:C34(Bool:C1537(Storage:C1525.ELC_handling[$key])))
	Use (Storage:C1525.ELC_handling)
		Storage:C1525.ELC_handling[$key]:=True:C214
	End use 
	
	$full:=OB Copy:C1225($info)
	PROCESS PROPERTIES:C336(Current process:C322; $name; $state; $time)
	$full.processNumber:=Current process:C322
	$full.processName:=$name
	$full.clientTime:=ELC_Now
	$full.client:=ELC_ClientInfo
	If ($trapped)
		$full.onErrCall:=ELC_trapMethod  // ダイアログを出さずに、このメソッドを実行した
	End if 
	If (Storage:C1525.ELC#Null:C1517)
		$full.sessionId:=ELC_Str(Storage:C1525.ELC.sessionId)
		If (Bool:C1537(Storage:C1525.ELC.started))
			CALL WORKER:C1389("ELC_Worker"; "ELC_W_Error"; $full)
		End if 
	End if 
	
	If ($trapped)
		$abort:=False:C215
	Else 
		$abort:=ELC_ShowErrorDialog($full)
	End if 
	
	Use (Storage:C1525.ELC_handling)
		Storage:C1525.ELC_handling[$key]:=False:C215
	End use 
End if 

// 「中断」になるときは、ELC_OnErrCall の指定と実行中の目印を消す
If ($abort)
	ELC_trapMethod:=""
	ELC_inTrap:=False:C215
End if 
