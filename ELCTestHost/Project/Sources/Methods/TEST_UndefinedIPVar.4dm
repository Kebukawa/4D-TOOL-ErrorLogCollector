//%attributes = {}
// テスト用: 定義されていないインタープロセス変数を参照する、わざと間違えたメソッド。
// <>TEST_NotDefined はどこでも宣言も代入もしていないので、参照した時点でエラーになる。
var $value : Text

$value:="（未設定）"
$value:=<>TEST_NotDefined+$value
ALERT("エラーのあと、処理が続きました（「続行」が選ばれました）。")
