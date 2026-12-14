//%attributes = {"shared":true,"lang":"en"}
// このクライアントでの ErrorLogCollector の状態を返す（テストや確認用）
#DECLARE()->$status : Object

var $logs; $pending : 4D:C1709.Folder
var $file : 4D:C1709.File
var $names : Collection

$status:=New object:C1471
If (Storage:C1525.ELC#Null:C1517)
	$status:=OB Copy:C1225(Storage:C1525.ELC)
End if 
$status.diagnosticLogRecording:=Get database parameter:C643(Diagnostic log recording:K37:69)
$status.debugLogRecording:=Get database parameter:C643(Debug log recording:K37:34)
$status.circularLogLimitation:=Get database parameter:C643(Circular log limitation:K37:76)
$status.componentErrorHandler:=Method called on error:C704(ek global:K92:2)
$logs:=ELC_LogsFolder
$status.logsFolder:=$logs.platformPath
$names:=New collection:C1472
For each ($file; ELC_LogFiles($logs))
	$names.push($file.fullName+" ("+String:C10($file.size)+" bytes)")
End for each 
$status.localLogFiles:=$names
$status.activeLogFiles:=ELC_ActiveLogNames
$pending:=$logs.folder("ELC_Pending")
$status.pendingBatches:=New collection:C1472
If ($pending.exists)
	$status.pendingBatches:=$pending.folders().extract("fullName")
End if 
