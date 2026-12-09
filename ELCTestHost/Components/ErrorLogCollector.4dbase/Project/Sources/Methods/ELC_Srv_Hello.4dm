//%attributes = {"invisible":true,"executedOnServer":true}
// [サーバー上で実行] クライアントの起動時に呼ばれる。
// セッションを登録し、設定とデバッグ対象かどうかを返す。
#DECLARE($sessionId : Text; $info : Object) -> $result : Object

var $identity; $settings; $client; $session; $lock; $changes : Object
var $previous : Text
var $old : 4D.Folder

ELC_ErrReset
$result:=New object("ok"; False; "error"; "")

If (Not(ELC_IsSessionId($sessionId)))
	$result.error:="セッションIDが正しくありません"
Else
	$identity:=ELC_S_Identity
	$settings:=ELC_S_Settings
	
	$session:=New object
	$session.sessionId:=$sessionId
	$session.machineName:=$identity.machineName
	$session.ip:=$identity.ip
	$session.userName:=$identity.userName
	$session.systemUserName:=$identity.systemUserName
	$session.startedAt:=ELC_Now
	$session.client:=$info
	$session.errors:=New collection
	
	$lock:=ELC_S_Lock
	Use ($lock)
		$client:=ELC_S_ClientsUpdate($identity.machineName; Null)
		$previous:=ELC_Str($client.lastSessionId)
		
		$changes:=New object
		$changes.ip:=$identity.ip
		$changes.userName:=$identity.userName
		$changes.systemUserName:=$identity.systemUserName
		$changes.lastSessionId:=$sessionId
		$changes.sessionStartedAt:=ELC_Now
		$changes.lastSeen:=ELC_Now
		$changes.debugActive:=False
		$changes.stopNow:=False
		$changes.componentVersion:=ELC_Version
		$client:=ELC_S_ClientsUpdate($identity.machineName; $changes)
		
		ELC_S_WriteJSON(ELC_S_SessionFolder($sessionId).file("session.json"); $session)
		
		// 前回のセッションで回収が済んでいれば、受信用の作業領域を片付ける
		If (($previous#"") && ($previous#$sessionId) && ELC_IsSessionId($previous))
			If (Not(ELC_S_HasIncomplete($previous)))
				$old:=ELC_S_SubFolder("sessions").folder($previous)
				If ($old.exists)
					$old.delete(Delete with contents)
				End if
			End if
		End if
	End use
	
	$result.machineName:=$identity.machineName
	$result.ip:=$identity.ip
	$result.debugTarget:=Bool($client.debugTarget)
	$result.settings:=$settings
	$result.ok:=Not(ELC_ErrHappened)
	If (Not($result.ok))
		$result.error:=ELC_ErrText
	End if
End if
