var $result : Object

ELC_ErrReset
$result:=ELC_Obj(ELC_Srv_AdminCleanSessions)
If (ELC_ErrHappened | Not(Bool($result.ok)))
	ALERT("整理できませんでした。"+Char(Carriage return)+ELC_ErrText+ELC_Str($result.error))
Else
	ALERT("受信用の作業領域を "+String($result.count)+" 件削除しました。")
End if
