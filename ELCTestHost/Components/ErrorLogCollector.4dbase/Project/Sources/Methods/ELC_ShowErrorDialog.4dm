//%attributes = {"invisible":true}
// 4D標準に近いエラーダイアログを表示し、「中断」が選ばれたら True を返す
#DECLARE($info : Object) -> $abort : Boolean

var $texts; $form : Object
var $window : Integer

$texts:=ELC_ErrorText($info)
$form:=New object
$form.summary:=$texts.summary
$form.details:=$texts.details
$form.note:="このエラーの情報とログは、サーバーに自動で回収されます。"
$form.abort:=True

$window:=Open form window("ELC_ErrorDialog"; Movable form dialog box; Horizontally centered; Vertically centered)
DIALOG("ELC_ErrorDialog"; $form)
CLOSE WINDOW($window)
$abort:=Bool($form.abort)
