// 管理画面のフォームメソッド
Case of 
	: (FORM Event:C1606.code=On Load:K2:1)
		ELC_Admin_Refresh  // ボタンの有効・無効もここで設定される
		SET TIMER:C645(60*30)  // 30秒ごとに読み直す
		// Logs フォルダの表示は、クライアントで実行しているときだけ使える
		OBJECT SET ENABLED:C1123(*; "bShowLogs"; Application type:C494#4D Server:K5:6)
	: (FORM Event:C1606.code=On Timer:K2:25)
		ELC_Admin_Refresh
End case 
