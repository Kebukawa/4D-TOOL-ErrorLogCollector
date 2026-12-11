//%attributes = {"invisible":true,"executedOnServer":true,"lang":"en"}
// [サーバー上で実行] クライアントの起動時に呼ばれる。
// セッションを登録し、設定とデバッグ対象かどうかを返す。
#DECLARE($sessionId : Text; $info : Object)->$result : Object

var $identity; $settings; $client; $session; $lock; $changes : Object
var $previous : Text
var $old : 4D:C1709.Folder

ELC_ErrReset
$result:=New object:C1471("ok"; False:C215; "error"; "")

If (Not:C34(ELC_IsSessionId($sessionId)))
	$result.error:="セッションIDが正しくありません"
Else 
	$identity:=ELC_S_Identity
	$settings:=ELC_S_Settings
	
	$session:=New object:C1471
	$session.sessionId:=$sessionId
	$session.machineName:=$identity.machineName
	$session.ip:=$identity.ip
	$session.userName:=$identity.userName
	$session.systemUserName:=$identity.systemUserName
	$session.startedAt:=ELC_Now
	$session.client:=$info
	$session.errors:=New collection:C1472
	
	$lock:=ELC_S_Lock
	Use ($lock)
		$client:=ELC_S_ClientsUpdate($identity.machineName; Null:C1517)
		$previous:=ELC_Str($client.lastSessionId)
		
		$changes:=New object:C1471
		$changes.ip:=$identity.ip
		$changes.userName:=$identity.userName
		$changes.systemUserName:=$identity.systemUserName
		$changes.lastSessionId:=$sessionId
		$changes.sessionStartedAt:=ELC_Now
		$changes.lastSeen:=ELC_Now
		$changes.debugActive:=False:C215
		$changes.stopNow:=False:C215
		$changes.componentVersion:=ELC_Version
		$client:=ELC_S_ClientsUpdate($identity.machineName; $changes)
		
		ELC_S_WriteJSON(ELC_S_SessionFolder($sessionId).file("session.json"); $session)
		
		// 前回のセッションで回収が済んでいれば、受信用の作業領域を片付ける
		If (($previous#"") && ($previous#$sessionId) && ELC_IsSessionId($previous))
			If (Not:C34(ELC_S_HasIncomplete($previous)))
				$old:=ELC_S_SubFolder("sessions").folder($previous)
				If ($old.exists)
					$old.delete(Delete with contents:K24:24)
				End if 
			End if 
		End if 
	End use 
	
	$result.machineName:=$identity.machineName
	$result.ip:=$identity.ip
	$result.debugTarget:=Bool:C1537($client.debugTarget)
	$result.settings:=$settings
	$result.ok:=Not:C34(ELC_ErrHappened)
	If (Not:C34($result.ok))
		$result.error:=ELC_ErrText
	End if 
End if 
