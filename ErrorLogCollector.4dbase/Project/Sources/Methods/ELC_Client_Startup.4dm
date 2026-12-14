//%attributes = {"invisible":true,"lang":"en"}
// クライアントの起動時の処理
// 1. 前回のセッションのログを退避フォルダに移す（4Dに上書きされないように）
// 2. 退避フォルダのログのうち、サーバーが必要とするものを送り、残りは削除する
// 3. サーバーにセッションを登録し、設定を受け取る
// 4. 診断ログ（デバッグ対象ならデバッグログも）を有効にし、定期処理を始める

var $sessionId; $previousId; $batchName : Text
var $logs; $pendingRoot; $batch : 4D:C1709.Folder
var $marker; $file : 4D:C1709.File
var $active; $empty : Collection
var $hello; $needed; $ship; $final : Object
var $process : Integer

$sessionId:=Generate UUID:C1066
Use (Storage:C1525)
	Storage:C1525.ELC:=New shared object:C1526("sessionId"; $sessionId; "started"; False:C215; "debugActive"; False:C215; "intervalSec"; 60; "chunkSize"; 1048576; "debugLogValue"; 6; "diagLevel"; "info"; "shipCount"; 0; "sentBytes"; 0; "errorCount"; 0; "lastShipAt"; ""; "lastShipError"; ""; "lastError"; ""; "startupLog"; ""; "machineName"; ""; "ip"; "")
	Storage:C1525.ELC_handling:=New shared object:C1526
End use 

// 4Dに古いログファイルを自動で消させない（削除はこのコンポーネントが受け持つ）
SET DATABASE PARAMETER:C642(Circular log limitation:K37:76; 0)

$logs:=ELC_LogsFolder
$pendingRoot:=$logs.folder("ELC_Pending")

// 旧版（SyntaxErrorCollector）が Logs フォルダに残した作業ファイルを片付ける
If ($logs.folder("SEC_Pending").exists)
	$logs.folder("SEC_Pending").delete(Delete with contents:K24:24)
End if 
If ($logs.file("SEC_session.txt").exists)
	$logs.file("SEC_session.txt").delete()
End if 

// 1. 前回のセッションのログを退避する
$marker:=$logs.file("ELC_session.txt")
$previousId:=""
If ($marker.exists)
	$previousId:=Replace string:C233(Replace string:C233($marker.getText(); Char:C90(Carriage return:K15:38); ""); Char:C90(Line feed:K15:40); "")
End if 
$batchName:=$previousId
If (Not:C34(ELC_IsSessionId($batchName)))
	$batchName:="unknown_"+ELC_Stamp
End if 
$active:=ELC_ActiveLogNames  // ホスト側で既にログが有効なら、書き込み中のファイルは動かさない
For each ($file; ELC_LogFiles($logs))
	If ($active.indexOf($file.fullName)<0)
		$batch:=$pendingRoot.folder($batchName)
		If (Not:C34($batch.exists))
			$batch.create()
		End if 
		If ($batch.file($file.fullName).exists)
			$batch.file($file.fullName).delete()
		End if 
		$file.moveTo($batch)
	End if 
End for each 
$marker.setText($sessionId)

// 2. 退避したログを、サーバーが必要とするときだけ送る
$empty:=New collection:C1472
If ($pendingRoot.exists)
	For each ($batch; $pendingRoot.folders())
		ELC_ErrReset
		$needed:=ELC_Srv_PendingNeeded($batch.fullName)
		$needed:=ELC_Obj($needed)
		Case of 
			: (ELC_ErrHappened)
				// サーバーに接続できないときは、次回の起動まで残しておく
			: (Not:C34(Bool:C1537($needed.ok)))
			: (Not:C34(Bool:C1537($needed.needed)))
				$batch.delete(Delete with contents:K24:24)
			Else 
				$ship:=ELC_ShipFolder($batch.fullName; $batch; $empty)
				$ship:=ELC_Obj($ship)
				If (Bool:C1537($ship.ok))
					$final:=ELC_Srv_Finalize($batch.fullName)
					$final:=ELC_Obj($final)
					If (Bool:C1537($final.ok))
						$batch.delete(Delete with contents:K24:24)
					End if 
				End if 
		End case 
	End for each 
End if 

// 3. セッションを登録する
ELC_ErrReset
$hello:=ELC_Srv_Hello($sessionId; ELC_ClientInfo)
$hello:=ELC_Obj($hello)
If (ELC_ErrHappened | Not:C34(Bool:C1537($hello.ok)))
	Use (Storage:C1525.ELC)
		Storage:C1525.ELC.startupLog:="サーバーへの登録に失敗しました: "+ELC_ErrText+ELC_Str($hello.error)
	End use 
Else 
	Use (Storage:C1525.ELC)
		Storage:C1525.ELC.machineName:=ELC_Str($hello.machineName)
		Storage:C1525.ELC.ip:=ELC_Str($hello.ip)
	End use 
	ELC_ApplySettings($hello.settings)
End if 

// 4. ログを有効にして、定期処理を始める
ELC_ApplyDiagLevel(ELC_Str(Storage:C1525.ELC.diagLevel))
SET DATABASE PARAMETER:C642(Diagnostic log recording:K37:69; 1)
If (Bool:C1537($hello.debugTarget))
	ELC_DebugStart
End if 
Use (Storage:C1525.ELC)
	Storage:C1525.ELC.started:=True:C214
	Storage:C1525.ELC.startedAt:=ELC_Now
	Storage:C1525.ELC.logsFolder:=$logs.platformPath
End use 
$process:=New process:C317("ELC_Ticker"; 0; "$ELC_Ticker")
