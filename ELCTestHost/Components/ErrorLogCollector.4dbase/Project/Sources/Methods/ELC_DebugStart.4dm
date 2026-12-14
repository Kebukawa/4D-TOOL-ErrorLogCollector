//%attributes = {"invisible":true,"lang":"en"}
// このマシンでデバッグログの記録を始める（すべてのプロセスが対象）。
// 同じセッションで一度止めたデバッグログが残っていれば、上書きされないよう先に送るか退避する。
var $logs; $pending : 4D:C1709.Folder
var $file : 4D:C1709.File

If (Not:C34(Bool:C1537(Storage:C1525.ELC.debugActive)))
	$logs:=ELC_LogsFolder
	If (ELC_HasDebugFiles($logs))
		ELC_ShipCurrent
		If (ELC_HasDebugFiles($logs))
			$pending:=$logs.folder("ELC_Pending").folder(Storage:C1525.ELC.sessionId)
			If (Not:C34($pending.exists))
				$pending.create()
			End if 
			For each ($file; ELC_LogFiles($logs))
				If (Position:C15("4DDebugLog"; $file.fullName)=1)
					$file.moveTo($pending)
				End if 
			End for each 
		End if 
	End if 
	SET DATABASE PARAMETER:C642(Debug log recording:K37:34; Num:C11(Storage:C1525.ELC.debugLogValue))
	Use (Storage:C1525.ELC)
		Storage:C1525.ELC.debugActive:=True:C214
		Storage:C1525.ELC.debugStartedAt:=ELC_Now
	End use 
End if 
