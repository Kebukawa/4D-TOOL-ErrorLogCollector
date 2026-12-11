//%attributes = {"invisible":true,"executedOnServer":true,"lang":"en"}
// [サーバー上で実行] 対象データベースの On Startup から、ELC_Install が挿入したブロックを取り除く（ELC_Uninstall から呼ばれる）。
#DECLARE()->$result : Object

var $startup : Text

$result:=New object:C1471("ok"; False:C215; "error"; "")
If (Is compiled mode:C492(*))
	$result.error:="対象データベースがコンパイルモードで動いているため、アンインストールできません。"
Else 
	ELC_ErrReset
	$startup:=""
	METHOD GET CODE:C1190("[databaseMethod]/onStartup"; $startup; 0; *)
	METHOD SET CODE:C1194("[databaseMethod]/onStartup"; ELC_StripBlock($startup); *)
	$result.ok:=Not:C34(ELC_ErrHappened)
	If (Not:C34($result.ok))
		$result.error:=ELC_ErrText
	End if 
End if 
