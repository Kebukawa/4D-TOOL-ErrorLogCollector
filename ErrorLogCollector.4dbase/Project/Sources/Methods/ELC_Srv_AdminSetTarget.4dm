//%attributes = {"invisible":true,"executedOnServer":true}
// [サーバー上で実行] 管理画面から、マシンをデバッグ対象にする・外す。
// $stopNow が True なら、そのマシンは次の問い合わせでデバッグログを止める。
// False なら、記録中のデバッグログは次回の起動から止まる。
#DECLARE($machineName : Text; $target : Boolean; $stopNow : Boolean) -> $result : Object

var $changes; $lock; $client : Object

ELC_ErrReset
$result:=New object("ok"; False; "error"; "")
Case of 
	: (Not(ELC_S_AdminAllowed))
		$result.error:="管理画面を使う権限がありません"
	: ($machineName="")
		$result.error:="マシン名が空です"
	Else 
		$changes:=New object("debugTarget"; $target; "stopNow"; $stopNow)
		If ($target)
			$changes.addedBy:="手動"
			$changes.addedAt:=ELC_Now
			$changes.stopNow:=False
		Else
			$changes.removedAt:=ELC_Now
		End if
		$lock:=ELC_S_Lock
		Use ($lock)
			$client:=ELC_S_ClientsUpdate($machineName; $changes)
		End use
		$result.ok:=Not(ELC_ErrHappened)
		If (Not($result.ok))
			$result.error:=ELC_ErrText
		End if
End case 
