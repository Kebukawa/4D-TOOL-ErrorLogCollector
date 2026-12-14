var $result : Object
var $name : Text

// 行を選んでいないときはボタンが無効になっている
If (Form:C1466.curClient#Null:C1517)
	$name:=ELC_Str(Form:C1466.curClient.machineName)
	CONFIRM:C162("「"+$name+"」を一覧から削除しますか？（回収済みのエラーは残ります）"; "削除"; "キャンセル")
	If (OK=1)
		ELC_ErrReset
		$result:=ELC_Obj(ELC_Srv_AdminForget($name))
		If (ELC_ErrHappened | Not:C34(Bool:C1537($result.ok)))
			ALERT:C41("削除できませんでした。"+Char:C90(Carriage return:K15:38)+ELC_ErrText+ELC_Str($result.error))
		End if 
		ELC_Admin_Refresh
	End if 
End if 
