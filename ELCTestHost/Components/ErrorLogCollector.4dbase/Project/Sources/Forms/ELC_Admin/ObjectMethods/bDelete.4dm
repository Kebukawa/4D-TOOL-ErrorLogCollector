var $result : Object
var $names : Collection

// 行を選んでいないときはボタンが無効になっている
If (Form:C1466.selCollected#Null:C1517)
	$names:=Form:C1466.selCollected.extract("folder")
	If ($names.length>0)
		CONFIRM:C162("選んだ "+String:C10($names.length)+" 件の回収フォルダを削除しますか？"; "削除"; "キャンセル")
		If (OK=1)
			ELC_ErrReset
			$result:=ELC_Obj(ELC_Srv_AdminDelete($names))
			If (ELC_ErrHappened | Not:C34(Bool:C1537($result.ok)))
				ALERT:C41("削除できませんでした。"+Char:C90(Carriage return:K15:38)+ELC_ErrText+ELC_Str($result.error))
			End if 
			Form:C1466.selFolder:=""
			ELC_Admin_Refresh
		End if 
	End if 
End if 
