//%attributes = {"invisible":true}
// ErrorLogCollector がインストール時に作ったエラー処理メソッドです。手で編集しないでください。
// エラーの情報を集めて ErrorLogCollector に渡し、「中断」が選ばれたら処理を中断します。

var $info : Object

$info:=New object
$info.errorCode:=Error
$info.errorMethod:=Error method
$info.errorLine:=Error line
$info.errorFormula:=Error formula
$info.errors:=Last errors
$info.callChain:=Call chain
If (ELC_OnHostError($info))
	ABORT
End if 
