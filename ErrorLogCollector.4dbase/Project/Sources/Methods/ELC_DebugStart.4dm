//%attributes = {"invisible":true}
// このマシンでデバッグログの記録を始める（すべてのプロセスが対象）。
// 同じセッションで一度止めたデバッグログが残っていれば、上書きされないよう先に送るか退避する。
var $logs; $pending : 4D.Folder
var $file : 4D.File

If (Not(Bool(Storage.ELC.debugActive)))
	$logs:=ELC_LogsFolder
	If (ELC_HasDebugFiles($logs))
		ELC_ShipCurrent
		If (ELC_HasDebugFiles($logs))
			$pending:=$logs.folder("ELC_Pending").folder(Storage.ELC.sessionId)
			If (Not($pending.exists))
				$pending.create()
			End if
			For each ($file; ELC_LogFiles($logs))
				If (Position("4DDebugLog"; $file.fullName)=1)
					$file.moveTo($pending)
				End if
			End for each
		End if
	End if
	SET DATABASE PARAMETER(Debug log recording; Num(Storage.ELC.debugLogValue))
	Use (Storage.ELC)
		Storage.ELC.debugActive:=True
		Storage.ELC.debugStartedAt:=ELC_Now
	End use
End if
