//%attributes = {"invisible":true}
// JSON ファイルを読んでオブジェクトを返す（ファイルがない・壊れているときは空のオブジェクト）。
// 型付きの Object 変数は Null でも Value type が Is object を返すため、Null かどうかで判定する。
#DECLARE($file : 4D.File) -> $object : Object

var $text : Text

$object:=Null
If ($file.exists)
	$text:=$file.getText()
	// JSON のオブジェクトでなければ読まない（壊れたファイルで JSON Parse のエラーを起こさない）
	If (ELC_IsJSONObjectText($text))
		$object:=JSON Parse($text)
	End if
End if
If ($object=Null)
	$object:=New object
End if
