//%attributes = {"invisible":true,"lang":"en"}
// [管理画面] 選んでいるマシンのデバッグ対象を切り替える
#DECLARE($target : Boolean; $stopNow : Boolean)

var $result : Object

// 行を選んでいないときはボタンが無効になっている
If (Form:C1466.curClient#Null:C1517)
	ELC_ErrReset
	$result:=ELC_Obj(ELC_Srv_AdminSetTarget(ELC_Str(Form:C1466.curClient.machineName); $target; $stopNow))
	If (ELC_ErrHappened | Not:C34(Bool:C1537($result.ok)))
		ALERT:C41("変更できませんでした。"+Char:C90(Carriage return:K15:38)+ELC_ErrText+ELC_Str($result.error))
	End if 
	ELC_Admin_Refresh
End if 
