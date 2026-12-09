//%attributes = {"invisible":true}
// 文字列が JSON のオブジェクト（空白を除いた最初の文字が "{"）に見えるかを返す
#DECLARE($text : Text) -> $isObject : Boolean

var $i; $code : Integer
var $done : Boolean

$isObject:=False
$done:=False
$i:=1
While (($i<=Length($text)) & Not($done))
	$code:=Character code(Substring($text; $i; 1))
	Case of 
		: (($code=32) | ($code=9) | ($code=10) | ($code=13) | ($code=65279))
			// 空白・タブ・改行・BOM は読み飛ばす
			$i:=$i+1
		Else 
			$isObject:=($code=123)  // "{"
			$done:=True
	End case 
End while
