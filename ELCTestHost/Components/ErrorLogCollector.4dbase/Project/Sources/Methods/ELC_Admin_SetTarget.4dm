//%attributes = {"invisible":true}
// [管理画面] 選んでいるマシンのデバッグ対象を切り替える
#DECLARE($target : Boolean; $stopNow : Boolean)

var $result : Object

If (Form.curClient=Null)
	ALERT("クライアントの一覧からマシンを選んでください。")
Else
	ELC_ErrReset
	$result:=ELC_Obj(ELC_Srv_AdminSetTarget(ELC_Str(Form.curClient.machineName); $target; $stopNow))
	If (ELC_ErrHappened | Not(Bool($result.ok)))
		ALERT("変更できませんでした。"+Char(Carriage return)+ELC_ErrText+ELC_Str($result.error))
	End if
	ELC_Admin_Refresh
End if
