//%attributes = {"invisible":true}
// オブジェクトを JSON ファイルに書く
#DECLARE($file : 4D.File; $object : Object)

$file.setText(JSON Stringify($object; *))
