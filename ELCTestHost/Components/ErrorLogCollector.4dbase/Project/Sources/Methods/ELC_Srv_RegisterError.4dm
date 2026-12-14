//%attributes = {"invisible":true,"executedOnServer":true,"lang":"en"}
// [サーバー上で実行] クライアントで起きたエラーを登録する。
// 「発生日時_IP」の回収フォルダを作って error.json と meta.json を書き、
// そのマシンをデバッグ対象にする。作ったフォルダ名を返す。
#DECLARE($sessionId : Text; $info : Object)->$result : Object

var $identity; $meta; $client; $session; $lock; $changes : Object
var $collected; $dest : 4D:C1709.Folder
var $base; $name : Text
var $count : Integer
var $sessionFile : 4D:C1709.File

ELC_ErrReset
$result:=New object:C1471("ok"; False:C215; "error"; ""; "folder"; "")

If (Not:C34(ELC_IsSessionId($sessionId)))
	$result.error:="セッションIDが正しくありません"
Else 
	$identity:=ELC_S_Identity
	$collected:=ELC_S_SubFolder("collected")
	$base:=ELC_Stamp+"_"+ELC_SafeName($identity.ip)
	
	$lock:=ELC_S_Lock
	Use ($lock)
		// 同じ秒に同じクライアントから届いたときは連番を付ける
		$name:=$base
		$count:=1
		While ($collected.folder($name).exists)
			$count:=$count+1
			$name:=$base+"_"+String:C10($count)
		End while 
		$dest:=$collected.folder($name)
		$dest.create()
		
		$meta:=New object:C1471
		$meta.folder:=$name
		$meta.sessionId:=$sessionId
		$meta.machineName:=$identity.machineName
		$meta.ip:=$identity.ip
		$meta.userName:=$identity.userName
		$meta.systemUserName:=$identity.systemUserName
		$meta.receivedAt:=ELC_Now
		$meta.clientTime:=ELC_Str($info.clientTime)
		$meta.snapshotDone:=False:C215
		$meta.componentVersion:=ELC_Version
		ELC_S_WriteJSON($dest.file("meta.json"); $meta)
		ELC_S_WriteJSON($dest.file("error.json"); $info)
		
		$client:=ELC_S_ClientsUpdate($identity.machineName; Null:C1517)
		$changes:=New object:C1471
		$changes.ip:=$identity.ip
		$changes.errorCount:=Num:C11($client.errorCount)+1
		$changes.lastErrorAt:=ELC_Now
		$changes.lastErrorFolder:=$name
		$changes.lastSeen:=ELC_Now
		$changes.stopNow:=False:C215
		If (Not:C34(Bool:C1537($client.debugTarget)))
			$changes.debugTarget:=True:C214
			$changes.addedBy:="自動（エラー）"
			$changes.addedAt:=ELC_Now
		End if 
		$client:=ELC_S_ClientsUpdate($identity.machineName; $changes)
		
		$sessionFile:=ELC_S_SessionFolder($sessionId).file("session.json")
		$session:=ELC_S_ReadJSON($sessionFile)
		If ($session.errors=Null:C1517)
			$session.errors:=New collection:C1472
		End if 
		$session.errors.push(New object:C1471("folder"; $name; "at"; ELC_Now; "snapshotDone"; False:C215))
		ELC_S_WriteJSON($sessionFile; $session)
	End use 
	
	$result.folder:=$name
	$result.ok:=Not:C34(ELC_ErrHappened)
	If (Not:C34($result.ok))
		$result.error:=ELC_ErrText
	End if 
End if 
