//%attributes = {}
// テスト用: 定義されていないインタープロセス変数を3回続けて参照する（間引きせずに3件とも回収されるかの確認）。
// ダイアログでは「続行」を選ぶ。
var $value : Text
var $i : Integer

For ($i; 1; 3)
	$value:=<>TEST_NotDefinedBurst+$value
End for 
ALERT("3回のエラーのあと、処理が続きました。")
