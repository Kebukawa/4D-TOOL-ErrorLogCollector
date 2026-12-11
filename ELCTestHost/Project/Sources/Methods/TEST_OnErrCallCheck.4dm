//%attributes = {"invisible":true}
// テスト用: 前のテストで「中断」が選ばれたあと、このプロセスに ELC_OnErrCall の指定が残っていないかを確かめる。
// 残っていたら不具合なので知らせて、指定を取り消す。
var $method : Text

$method:=ELC_MethodCalledOnError
If ($method#"")
	ALERT("ELC_OnErrCall の指定が残っています: "+$method+"（不具合です）。指定を取り消してから続けます。")
	ELC_OnErrCall("")
End if 
