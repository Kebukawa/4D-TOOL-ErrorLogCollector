//%attributes = {"invisible":true}
// テスト用ダイアログのプロセス
var $window : Integer

// * を付けると、ウィンドウの位置が記憶され、次回は前回の位置に表示される（中央に置くのは最初の1回だけ）
$window:=Open form window("TEST_Panel"; Plain form window; Horizontally centered; Vertically centered; *)
SET WINDOW TITLE("ログ収集コンポーネント テスト用ダイアログ"; $window)
DIALOG("TEST_Panel"; New object)
CLOSE WINDOW($window)
