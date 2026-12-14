var $result : Object

ELC_ErrReset
$result:=ELC_Obj(ELC_Srv_AdminCleanSessions)
If (ELC_ErrHappened | Not:C34(Bool:C1537($result.ok)))
	ALERT:C41("整理できませんでした。"+Char:C90(Carriage return:K15:38)+ELC_ErrText+ELC_Str($result.error))
Else 
	ALERT:C41("受信用の作業領域を "+String:C10($result.count)+" 件削除しました。")
End if 
