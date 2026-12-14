//%attributes = {"invisible":true,"lang":"en"}
// 文字列を読み取り専用のウィンドウ（モーダル）で表示する（インストール結果や状態の表示用）
// 管理画面のエラー内容は ELC_Admin_ShowError がモードレスのウィンドウで表示する
#DECLARE($title : Text; $text : Text)

var $form : Object
var $window : Integer

$form:=New object:C1471("title"; $title; "text"; $text)
$window:=Open form window:C675("ELC_TextView"; Movable form dialog box:K39:8; Horizontally centered:K39:1; Vertically centered:K39:4)
SET WINDOW TITLE:C213($title; $window)
DIALOG:C40("ELC_TextView"; $form)
CLOSE WINDOW:C154($window)
