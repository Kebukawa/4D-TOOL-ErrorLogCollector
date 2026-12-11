//%attributes = {"invisible":true,"shared":true}
// ホストのエラー処理メソッド（ELC_HostErrorHandler）から呼ばれる。
// エラー情報をワーカーに渡して回収を依頼し、4D標準に近いエラーダイアログを表示する。
// 戻り値が True なら、呼び出し側は ABORT で処理を中断する。
// ELC_OnErrCall でメソッドが指定されている区間では、ダイアログを出さずに False を返す
// （指定されたメソッドは、呼び出し側の ELC_HostErrorHandler が実行する）。
// 「中断」になるときは、ELC_OnErrCall の指定と、指定されたメソッドを実行中の目印を消す
// （ABORT すると、区間の終わりの ELC_OnErrCall("") や ELC_TrapEnd まで戻らないため）。
#DECLARE($info : Object) -> $abort : Boolean

var $full : Object
var $key; $name : Text
var $state; $time : Integer
var $trapped : Boolean

ELC_ErrReset
$abort:=True
$key:=String(Current process)

// ELC_OnErrCall の区間の中か（指定されたメソッドを実行中のエラーは、区間の外として扱う）
// 指定されたメソッドを実行できるのは新しい ELC_HostErrorHandler だけなので、handlerVersion も確かめる
ELC_TrapVars
$trapped:=(ELC_trapMethod#"") & Not(ELC_inTrap) & (Num($info.handlerVersion)>=2)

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
	If ($trapped)
		$full.onErrCall:=ELC_trapMethod  // ダイアログを出さずに、このメソッドを実行した
	End if 
	If (Storage.ELC#Null)
		$full.sessionId:=ELC_Str(Storage.ELC.sessionId)
		If (Bool(Storage.ELC.started))
			CALL WORKER("ELC_Worker"; "ELC_W_Error"; $full)
		End if
	End if
	
	If ($trapped)
		$abort:=False
	Else 
		$abort:=ELC_ShowErrorDialog($full)
	End if 
	
	Use (Storage.ELC_handling)
		Storage.ELC_handling[$key]:=False
	End use
End if

// 「中断」になるときは、ELC_OnErrCall の指定と実行中の目印を消す
If ($abort)
	ELC_trapMethod:=""
	ELC_inTrap:=False
End if 
