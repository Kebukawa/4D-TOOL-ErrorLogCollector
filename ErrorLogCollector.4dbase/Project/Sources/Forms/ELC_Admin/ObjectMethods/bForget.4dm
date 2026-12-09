var $result : Object
var $name : Text

If (Form.curClient=Null)
	ALERT("クライアントの一覧からマシンを選んでください。")
Else
	$name:=ELC_Str(Form.curClient.machineName)
	CONFIRM("「"+$name+"」を一覧から削除しますか？（回収済みのエラーは残ります）"; "削除"; "キャンセル")
	If (OK=1)
		ELC_ErrReset
		$result:=ELC_Obj(ELC_Srv_AdminForget($name))
		If (ELC_ErrHappened | Not(Bool($result.ok)))
			ALERT("削除できませんでした。"+Char(Carriage return)+ELC_ErrText+ELC_Str($result.error))
		End if
		ELC_Admin_Refresh
	End if
End if
