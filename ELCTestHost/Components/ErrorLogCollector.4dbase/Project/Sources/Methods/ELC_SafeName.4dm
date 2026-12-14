//%attributes = {"invisible":true,"lang":"en"}
// IP アドレスなどをフォルダ名に使える文字だけにする（英数字とハイフン）
#DECLARE($text : Text)->$safe : Text

var $i : Integer
var $char : Text

$safe:=""
For ($i; 1; Length:C16($text))
	$char:=Substring:C12($text; $i; 1)
	If (Match regex:C1019("^[A-Za-z0-9]$"; $char))
		$safe:=$safe+$char
	Else 
		$safe:=$safe+"-"
	End if 
End for 
If ($safe="")
	$safe:="unknown"
End if 
