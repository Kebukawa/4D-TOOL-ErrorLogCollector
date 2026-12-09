//%attributes = {"shared":true}
// このクライアントでの ErrorLogCollector の状態を返す（テストや確認用）
#DECLARE() -> $status : Object

var $logs; $pending : 4D.Folder
var $file : 4D.File
var $names : Collection

$status:=New object
If (Storage.ELC#Null)
	$status:=OB Copy(Storage.ELC)
End if
$status.diagnosticLogRecording:=Get database parameter(Diagnostic log recording)
$status.debugLogRecording:=Get database parameter(Debug log recording)
$status.circularLogLimitation:=Get database parameter(Circular log limitation)
$status.componentErrorHandler:=Method called on error(ek global)
$logs:=ELC_LogsFolder
$status.logsFolder:=$logs.platformPath
$names:=New collection
For each ($file; ELC_LogFiles($logs))
	$names.push($file.fullName+" ("+String($file.size)+" bytes)")
End for each
$status.localLogFiles:=$names
$status.activeLogFiles:=ELC_ActiveLogNames
$pending:=$logs.folder("ELC_Pending")
$status.pendingBatches:=New collection
If ($pending.exists)
	$status.pendingBatches:=$pending.folders().extract("fullName")
End if
