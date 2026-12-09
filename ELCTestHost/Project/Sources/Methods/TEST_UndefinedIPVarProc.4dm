//%attributes = {}
// テスト用: 別のプロセスで TEST_UndefinedIPVar を実行する（どのプロセスのエラーも拾えるかの確認）
var $process : Integer

$process:=New process("TEST_UndefinedIPVar"; 0; "未定義の変数のテスト")
