//%attributes = {"invisible":true}
// 文字列を読み取り専用のウィンドウ（モーダル）で表示する（インストール結果や状態の表示用）
// 管理画面のエラー内容は ELC_Admin_ShowError がモードレスのウィンドウで表示する
#DECLARE($title : Text; $text : Text)

var $form : Object
var $window : Integer

$form:=New object("title"; $title; "text"; $text)
$window:=Open form window("ELC_TextView"; Movable form dialog box; Horizontally centered; Vertically centered)
SET WINDOW TITLE($title; $window)
DIALOG("ELC_TextView"; $form)
CLOSE WINDOW($window)
