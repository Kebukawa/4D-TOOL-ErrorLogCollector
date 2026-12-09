//%attributes = {"invisible":true}
// IP アドレスなどをフォルダ名に使える文字だけにする（英数字とハイフン）
#DECLARE($text : Text) -> $safe : Text

var $i : Integer
var $char : Text

$safe:=""
For ($i; 1; Length($text))
	$char:=Substring($text; $i; 1)
	If (Match regex("^[A-Za-z0-9]$"; $char))
		$safe:=$safe+$char
	Else
		$safe:=$safe+"-"
	End if
End for
If ($safe="")
	$safe:="unknown"
End if
