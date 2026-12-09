//%attributes = {}
// テスト用: ローカルのエラー処理（ON ERR CALL ... ek local）が有効な間は、
// エラーが ErrorLogCollector に届かないことを確かめる（回収されないのが正しい動き）
var $value : Text
var $previous : Text

$previous:=Method called on error(ek local)
ON ERR CALL("TEST_LocalErr"; ek local)
$value:=<>TEST_NotDefinedLocal+$value
ON ERR CALL($previous; ek local)
ALERT("ローカルのエラー処理が動きました。このエラーは回収されません（それが正しい動きです）。")
