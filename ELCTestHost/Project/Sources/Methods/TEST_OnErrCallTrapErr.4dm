//%attributes = {"invisible":true}
// テスト用: ELC_OnErrCall で指定する、中でわざとエラーを起こすエラー処理メソッド。
// <>TEST_NotDefinedInTrap はどこでも宣言も代入もしていないので、参照した時点でエラーになる。
var $value : Text

$value:="（未設定）"
$value:=<>TEST_NotDefinedInTrap+$value
