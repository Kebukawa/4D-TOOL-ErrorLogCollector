var $result : Object

ELC_ErrReset
$result:=ELC_Obj(ELC_Srv_AdminSaveSettings(Form:C1466.settings))
If (ELC_ErrHappened | Not:C34(Bool:C1537($result.ok)))
	ALERT:C41("保存できませんでした。"+Char:C90(Carriage return:K15:38)+ELC_ErrText+ELC_Str($result.error))
Else 
	ALERT:C41("設定を保存しました。各クライアントには次の問い合わせのときに反映されます。")
End if 
