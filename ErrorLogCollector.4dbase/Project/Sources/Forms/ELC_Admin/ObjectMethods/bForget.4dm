var $result : Object
var $name : Text

// 行を選んでいないときはボタンが無効になっている
If (Form.curClient#Null)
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
