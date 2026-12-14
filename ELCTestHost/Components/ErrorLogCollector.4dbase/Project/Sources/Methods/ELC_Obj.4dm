//%attributes = {"invisible":true,"lang":"en"}
// オブジェクトでなければ空のオブジェクトを返す（サーバー呼び出しが失敗して Null が返ったときの備え）
#DECLARE($value : Variant)->$object : Object

If (Value type:C1509($value)=Is object:K8:27)
	$object:=$value
Else 
	$object:=New object:C1471
End if 
If ($object=Null:C1517)
	$object:=New object:C1471
End if 
