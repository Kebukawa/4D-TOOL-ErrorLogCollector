//%attributes = {"invisible":true,"executedOnServer":true,"lang":"en"}
// [サーバー上で実行] クライアントのワーカーから定期的に呼ばれる。
// クライアントの状態を記録し、管理画面での指示（デバッグログの開始・停止）と設定を返す。
#DECLARE($sessionId : Text; $status : Object)->$result : Object

var $identity; $client; $lock; $changes : Object

ELC_ErrReset
$result:=New object:C1471("ok"; False:C215; "error"; "")
If (Not:C34(ELC_IsSessionId($sessionId)))
	$result.error:="セッションIDが正しくありません"
Else 
	$identity:=ELC_S_Identity
	$changes:=New object:C1471
	$changes.ip:=$identity.ip
	$changes.lastSeen:=ELC_Now
	$changes.lastSessionId:=$sessionId
	$changes.debugActive:=Bool:C1537($status.debugActive)
	$changes.lastShipAt:=ELC_Str($status.lastShipAt)
	$changes.lastShipError:=ELC_Str($status.lastShipError)
	$lock:=ELC_S_Lock
	Use ($lock)
		$client:=ELC_S_ClientsUpdate($identity.machineName; $changes)
	End use 
	$result.debugTarget:=Bool:C1537($client.debugTarget)
	$result.stopNow:=Bool:C1537($client.stopNow)
	$result.settings:=ELC_S_Settings
	$result.ok:=Not:C34(ELC_ErrHappened)
	If (Not:C34($result.ok))
		$result.error:=ELC_ErrText
	End if 
End if 
