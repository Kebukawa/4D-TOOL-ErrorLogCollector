//%attributes = {"invisible":true}
// Null や未定義を空文字にして文字列に変換する
#DECLARE($value : Variant) -> $text : Text

$text:=""
If ($value#Null)
	$text:=String($value)
End if
