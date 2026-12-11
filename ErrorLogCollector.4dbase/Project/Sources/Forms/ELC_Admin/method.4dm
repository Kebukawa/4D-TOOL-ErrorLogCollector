// 管理画面のフォームメソッド
Case of 
	: (FORM Event.code=On Load)
		ELC_Admin_Refresh  // ボタンの有効・無効もここで設定される
		SET TIMER(60*30)  // 30秒ごとに読み直す
		// Logs フォルダの表示は、クライアントで実行しているときだけ使える
		OBJECT SET ENABLED(*; "bShowLogs"; Application type#4D Server)
	: (FORM Event.code=On Timer)
		ELC_Admin_Refresh
End case 
