//%attributes = {"invisible":true}
// 管理画面のプロセス
var $check; $form : Object
var $window : Integer

ELC_ErrReset
$check:=ELC_Obj(ELC_Srv_GetSettings)
Case of 
	: (ELC_ErrHappened)
		ALERT("サーバーに接続できません。"+Char(Carriage return)+ELC_ErrText)
	: (Not(Bool($check.adminAllowed)))
		ALERT("管理画面を使う権限がありません（グループ: "+ELC_Str($check.settings.adminGroup)+"）。")
	Else 
		$form:=New object("clients"; New collection; "collected"; New collection; "settings"; OB Copy($check.settings); "status"; "")
		// * を付けると、ウィンドウの位置と大きさが記憶され、次回は前回閉じた位置に表示される（中央に置くのは最初の1回だけ）
		$window:=Open form window("ELC_Admin"; Plain form window; Horizontally centered; Vertically centered; *)
		SET WINDOW TITLE("ログ収集管理画面"; $window)
		DIALOG("ELC_Admin"; $form)
		CLOSE WINDOW($window)
End case 
