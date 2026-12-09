//%attributes = {"invisible":true}
// 文字列を読み取り専用のウィンドウで表示する（インストール結果や error.json の表示用）
#DECLARE($title : Text; $text : Text)

var $form : Object
var $window : Integer

$form:=New object("title"; $title; "text"; $text)
$window:=Open form window("ELC_TextView"; Movable form dialog box; Horizontally centered; Vertically centered)
SET WINDOW TITLE($title; $window)
DIALOG("ELC_TextView"; $form)
CLOSE WINDOW($window)
