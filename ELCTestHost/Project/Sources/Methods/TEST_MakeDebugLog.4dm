//%attributes = {}
// テスト用: デバッグログを大量に出す（デバッグ対象のマシンで、10MBごとのファイル分割と送信を確かめる）
var $i; $total : Integer

$total:=0
For ($i; 1; 200000)
	$total:=$total+TEST_Add($i; 1)
End for
ALERT("終わりました。合計: "+String($total))
