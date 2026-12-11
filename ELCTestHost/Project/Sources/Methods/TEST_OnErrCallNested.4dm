//%attributes = {}
// テスト用: ELC_OnErrCall で指定したメソッド（TEST_OnErrCallTrapErr）の中で、さらにエラーが起きたとき。
// 指定したメソッドの中のエラーでは、通常のダイアログが表示される。
// ・「続行」: 処理が続き、区間の終わりで指定が取り消される。
// ・「中断」: 処理が中断され、ELC_OnErrCall の指定も取り消される。
//   続けてどちらかの ELC_OnErrCall のテストを実行し、指定が残っていないこと（TEST_OnErrCallCheck）と、
//   TEST_OnErrCall の実行回数が 1 になること（実行中の目印も消えていること）を確かめる。
var $value; $inside : Text

TEST_OnErrCallCheck
$value:="（未設定）"

ELC_OnErrCall("TEST_OnErrCallTrapErr")
$value:=<>TEST_NotDefinedOnErrCall+$value
$inside:=ELC_MethodCalledOnError
ELC_OnErrCall("")

ALERT("「続行」が選ばれ、処理が続きました。区間の中の指定: "+$inside+"（TEST_OnErrCallTrapErr が正しい）")
