//%attributes = {}
// テスト用: ELC_OnErrCall で、区間を限ってエラー処理メソッド（TEST_OnErrCallTrap）を動かす。
// 区間の中のエラーでは、ダイアログは表示されず、TEST_OnErrCallTrap が実行されて処理が続く（エラーは回収される）。
var $value; $inside; $outside; $cr; $message : Text
var TEST_trapCount : Integer
var TEST_trapError : Integer

TEST_OnErrCallCheck
TEST_trapCount:=0
TEST_trapError:=0
$value:="（未設定）"

ELC_OnErrCall("TEST_OnErrCallTrap")
$value:=<>TEST_NotDefinedOnErrCall+$value
$inside:=ELC_MethodCalledOnError
ELC_OnErrCall("")
$outside:=ELC_MethodCalledOnError

$cr:=Char(Carriage return)
$message:="ダイアログは表示されずに、処理が続きました。"+$cr
$message:=$message+"TEST_OnErrCallTrap の実行回数: "+String(TEST_trapCount)+"（1 が正しい）"+$cr
$message:=$message+"TEST_OnErrCallTrap で見た Error: "+String(TEST_trapError)+"（0 以外が正しい）"+$cr
$message:=$message+"区間の中の指定: "+$inside+$cr
$message:=$message+"区間を抜けたあとの指定: 「"+$outside+"」（空が正しい）"
ALERT($message)
