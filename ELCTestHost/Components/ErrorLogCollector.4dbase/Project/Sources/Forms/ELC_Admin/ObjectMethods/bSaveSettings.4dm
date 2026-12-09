var $result : Object

ELC_ErrReset
$result:=ELC_Obj(ELC_Srv_AdminSaveSettings(Form.settings))
If (ELC_ErrHappened | Not(Bool($result.ok)))
	ALERT("保存できませんでした。"+Char(Carriage return)+ELC_ErrText+ELC_Str($result.error))
Else
	ALERT("設定を保存しました。各クライアントには次の問い合わせのときに反映されます。")
End if
