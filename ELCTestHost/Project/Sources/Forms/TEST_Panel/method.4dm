// テスト用ダイアログのフォームメソッド
Case of 
	: (FORM Event.code=On Load)
		TEST_Panel_Update
	: (FORM Event.code=On Activate)
		// 管理画面などから戻ったときに状態を表示し直す
		TEST_Panel_Update
End case 
