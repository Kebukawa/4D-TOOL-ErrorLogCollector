var $result : Object
var $names : Collection

If (Form.selCollected=Null)
	ALERT("回収したエラーの一覧からフォルダを選んでください。")
Else
	$names:=Form.selCollected.extract("folder")
	If ($names.length=0)
		ALERT("回収したエラーの一覧からフォルダを選んでください。")
	Else
		CONFIRM("選んだ "+String($names.length)+" 件の回収フォルダを削除しますか？"; "削除"; "キャンセル")
		If (OK=1)
			ELC_ErrReset
			$result:=ELC_Obj(ELC_Srv_AdminDelete($names))
			If (ELC_ErrHappened | Not(Bool($result.ok)))
				ALERT("削除できませんでした。"+Char(Carriage return)+ELC_ErrText+ELC_Str($result.error))
			End if
			Form.selFolder:=""
			ELC_Admin_Refresh
		End if
	End if
End if
