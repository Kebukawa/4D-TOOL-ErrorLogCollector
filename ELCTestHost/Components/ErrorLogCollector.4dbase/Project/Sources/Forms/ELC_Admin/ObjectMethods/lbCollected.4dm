// 選んだ回収フォルダを覚えておく。ダブルクリックでエラー内容を表示する
Case of 
	: (FORM Event.code=On Selection Change)
		If (Form.curCollected#Null)
			Form.selFolder:=Form.curCollected.folder
		Else
			Form.selFolder:=""
		End if
	: (FORM Event.code=On Double Clicked)
		ELC_Admin_ShowError
End case 
