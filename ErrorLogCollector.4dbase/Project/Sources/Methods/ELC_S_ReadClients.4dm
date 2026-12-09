//%attributes = {"invisible":true}
// clients.json を読む。ファイルがない・壊れているときは、
// 残っているセッション情報（sessions/*/session.json）と回収フォルダ（collected/*/meta.json）から作り直す。
// 呼び出し側で Use(ELC_S_Lock) の中から呼ぶこと。
#DECLARE() -> $clients : Object

var $file; $sessionFile : 4D.File
var $folder : 4D.Folder
var $session; $meta; $client : Object
var $name : Text
var $rebuild : Boolean

$file:=ELC_S_Root.file("clients.json")
$clients:=ELC_S_ReadJSON($file)
// 作り直すのは、ファイルがないか壊れているときだけ（一覧から削除して空になった {} は作り直さない）
$rebuild:=True
If ($file.exists)
	$rebuild:=Not(ELC_IsJSONObjectText($file.getText()))
End if
If ($rebuild)
	// セッション情報から、マシンごとの最後のセッションを集める
	For each ($folder; ELC_S_SubFolder("sessions").folders())
		$sessionFile:=$folder.file("session.json")
		If ($sessionFile.exists)
			$session:=ELC_S_ReadJSON($sessionFile)
			$name:=ELC_Str($session.machineName)
			If ($name#"")
				$client:=$clients[$name]
				If ($client=Null)
					$client:=New object("machineName"; $name; "debugTarget"; False; "addedBy"; ""; "errorCount"; 0; "firstSeen"; ELC_Str($session.startedAt))
					$clients[$name]:=$client
				End if
				If (ELC_Str($session.startedAt)>=ELC_Str($client.sessionStartedAt))
					$client.sessionStartedAt:=ELC_Str($session.startedAt)
					$client.lastSessionId:=ELC_Str($session.sessionId)
					$client.ip:=ELC_Str($session.ip)
					$client.userName:=ELC_Str($session.userName)
					$client.systemUserName:=ELC_Str($session.systemUserName)
					If (ELC_Str($session.startedAt)>ELC_Str($client.lastSeen))
						$client.lastSeen:=ELC_Str($session.startedAt)
					End if
				End if
			End if
		End if
	End for each
	// 回収フォルダから、エラーの件数と最後のエラーを集める（エラーを起こしたマシンはデバッグ対象）
	For each ($folder; ELC_S_SubFolder("collected").folders())
		If (ELC_IsCollectedName($folder.fullName))
			$meta:=ELC_S_ReadJSON($folder.file("meta.json"))
			$name:=ELC_Str($meta.machineName)
			If ($name#"")
				$client:=$clients[$name]
				If ($client=Null)
					$client:=New object("machineName"; $name; "debugTarget"; False; "addedBy"; ""; "errorCount"; 0; "firstSeen"; ELC_Str($meta.receivedAt))
					$client.ip:=ELC_Str($meta.ip)
					$client.userName:=ELC_Str($meta.userName)
					$client.systemUserName:=ELC_Str($meta.systemUserName)
					$client.lastSessionId:=ELC_Str($meta.sessionId)
					$clients[$name]:=$client
				End if
				$client.errorCount:=Num($client.errorCount)+1
				If (ELC_Str($meta.receivedAt)>ELC_Str($client.lastErrorAt))
					$client.lastErrorAt:=ELC_Str($meta.receivedAt)
					$client.lastErrorFolder:=$folder.fullName
				End if
				If (ELC_Str($meta.receivedAt)>ELC_Str($client.lastSeen))
					$client.lastSeen:=ELC_Str($meta.receivedAt)
				End if
				If (Not(Bool($client.debugTarget)))
					$client.debugTarget:=True
					$client.addedBy:="自動（エラー）"
				End if
			End if
		End if
	End for each
	ELC_S_WriteJSON($file; $clients)
End if
