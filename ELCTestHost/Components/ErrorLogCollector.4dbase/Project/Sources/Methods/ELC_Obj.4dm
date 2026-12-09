//%attributes = {"invisible":true}
// オブジェクトでなければ空のオブジェクトを返す（サーバー呼び出しが失敗して Null が返ったときの備え）
#DECLARE($value : Variant) -> $object : Object

If (Value type($value)=Is object)
	$object:=$value
Else
	$object:=New object
End if
If ($object=Null)
	$object:=New object
End if
