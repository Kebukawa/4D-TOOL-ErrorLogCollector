//%attributes = {"invisible":true,"lang":"en"}
// 4D標準に近いエラーダイアログを表示し、「中断」が選ばれたら True を返す
#DECLARE($info : Object)->$abort : Boolean

var $texts; $form : Object
var $window : Integer

$texts:=ELC_ErrorText($info)
$form:=New object:C1471
$form.summary:=$texts.summary
$form.details:=$texts.details
$form.note:="このエラーの情報とログは、サーバーに自動で回収されます。"
$form.abort:=True:C214

$window:=Open form window:C675("ELC_ErrorDialog"; Movable form dialog box:K39:8; Horizontally centered:K39:1; Vertically centered:K39:4)
DIALOG:C40("ELC_ErrorDialog"; $form)
CLOSE WINDOW:C154($window)
$abort:=Bool:C1537($form.abort)
