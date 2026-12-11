//%attributes = {"invisible":true,"lang":"en"}
// 文字列が JSON のオブジェクト（空白を除いた最初の文字が "{"）に見えるかを返す
#DECLARE($text : Text)->$isObject : Boolean

var $i; $code : Integer
var $done : Boolean

$isObject:=False:C215
$done:=False:C215
$i:=1
While (($i<=Length:C16($text)) & Not:C34($done))
	$code:=Character code:C91(Substring:C12($text; $i; 1))
	Case of 
		: (($code=32) | ($code=9) | ($code=10) | ($code=13) | ($code=65279))
			// 空白・タブ・改行・BOM は読み飛ばす
			$i:=$i+1
		Else 
			$isObject:=($code=123)  // "{"
			$done:=True:C214
	End case 
End while 
