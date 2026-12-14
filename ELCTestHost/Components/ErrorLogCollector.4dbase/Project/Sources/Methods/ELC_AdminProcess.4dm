//%attributes = {"invisible":true,"lang":"en"}
// 管理画面のプロセス
var $check; $form : Object
var $window : Integer

ELC_ErrReset
$check:=ELC_Obj(ELC_Srv_GetSettings)
Case of 
	: (ELC_ErrHappened)
		ALERT:C41("サーバーに接続できません。"+Char:C90(Carriage return:K15:38)+ELC_ErrText)
	: (Not:C34(Bool:C1537($check.adminAllowed)))
		ALERT:C41("管理画面を使う権限がありません（グループ: "+ELC_Str($check.settings.adminGroup)+"）。")
	Else 
		$form:=New object:C1471("clients"; New collection:C1472; "collected"; New collection:C1472; "settings"; OB Copy:C1225($check.settings); "status"; ""; "version"; "バージョン "+ELC_Version)
		// * を付けると、ウィンドウの位置と大きさが記憶され、次回は前回閉じた位置に表示される（中央に置くのは最初の1回だけ）
		$window:=Open form window:C675("ELC_Admin"; Plain form window:K39:10; Horizontally centered:K39:1; Vertically centered:K39:4; *)
		SET WINDOW TITLE:C213("ログ収集管理画面"; $window)
		DIALOG:C40("ELC_Admin"; $form)
		CLOSE WINDOW:C154($window)
End case 
