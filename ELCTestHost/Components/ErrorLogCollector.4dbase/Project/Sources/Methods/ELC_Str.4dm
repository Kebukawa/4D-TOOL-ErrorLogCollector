//%attributes = {"invisible":true,"lang":"en"}
// Null や未定義を空文字にして文字列に変換する
#DECLARE($value : Variant)->$text : Text

$text:=""
If ($value#Null:C1517)
	$text:=String:C10($value)
End if 
