//%attributes = {}
// テスト用ダイアログを開く
var $process : Integer

$process:=New process("TEST_PanelProcess"; 0; "テスト用ダイアログ"; *)
If ($process>0)
	BRING TO FRONT($process)
End if
