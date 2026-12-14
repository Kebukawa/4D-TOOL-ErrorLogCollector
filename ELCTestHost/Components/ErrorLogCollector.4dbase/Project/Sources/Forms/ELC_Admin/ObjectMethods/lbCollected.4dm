// 選んだ回収フォルダを覚えておく。ダブルクリックでエラー内容を表示する
Case of 
	: (FORM Event:C1606.code=On Selection Change:K2:29)
		If (Form:C1466.curCollected#Null:C1517)
			Form:C1466.selFolder:=Form:C1466.curCollected.folder
		Else 
			Form:C1466.selFolder:=""
		End if 
		ELC_Admin_UpdateButtons
	: (FORM Event:C1606.code=On Double Clicked:K2:5)
		ELC_Admin_ShowError
End case 
