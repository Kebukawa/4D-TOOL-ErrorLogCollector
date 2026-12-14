// 選んだマシンを覚えておく（読み直したあとに選び直すため）
If (FORM Event:C1606.code=On Selection Change:K2:29)
	If (Form:C1466.curClient#Null:C1517)
		Form:C1466.selMachine:=Form:C1466.curClient.machineName
	Else 
		Form:C1466.selMachine:=""
	End if 
	ELC_Admin_UpdateButtons
End if 
