//%attributes = {"invisible":true,"lang":"en"}
// オブジェクトを JSON ファイルに書く
#DECLARE($file : 4D:C1709.File; $object : Object)

$file.setText(JSON Stringify:C1217($object; *))
