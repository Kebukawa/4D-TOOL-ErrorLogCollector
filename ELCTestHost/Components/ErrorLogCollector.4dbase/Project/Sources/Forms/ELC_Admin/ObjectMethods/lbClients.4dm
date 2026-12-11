// 選んだマシンを覚えておく（読み直したあとに選び直すため）
If (FORM Event.code=On Selection Change)
	If (Form.curClient#Null)
		Form.selMachine:=Form.curClient.machineName
	Else
		Form.selMachine:=""
	End if
	ELC_Admin_UpdateButtons
End if
