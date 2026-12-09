//%attributes = {"invisible":true,"executedOnServer":true}
// [サーバー上で実行] 対象データベースの On Startup から、ELC_Install が挿入したブロックを取り除く（ELC_Uninstall から呼ばれる）。
#DECLARE() -> $result : Object

var $startup : Text

$result:=New object("ok"; False; "error"; "")
If (Is compiled mode(*))
	$result.error:="対象データベースがコンパイルモードで動いているため、アンインストールできません。"
Else
	ELC_ErrReset
	$startup:=""
	METHOD GET CODE("[databaseMethod]/onStartup"; $startup; 0; *)
	METHOD SET CODE("[databaseMethod]/onStartup"; ELC_StripBlock($startup); *)
	$result.ok:=Not(ELC_ErrHappened)
	If (Not($result.ok))
		$result.error:=ELC_ErrText
	End if
End if
