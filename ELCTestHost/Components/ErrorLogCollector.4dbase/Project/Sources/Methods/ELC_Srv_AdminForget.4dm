//%attributes = {"invisible":true,"executedOnServer":true,"lang":"en"}
// [サーバー上で実行] 管理画面から、マシンをクライアントの一覧から削除する（回収済みのエラーは残る）
#DECLARE($machineName : Text)->$result : Object

var $file : 4D:C1709.File
var $clients; $lock : Object

ELC_ErrReset
$result:=New object:C1471("ok"; False:C215; "error"; "")
If (Not:C34(ELC_S_AdminAllowed))
	$result.error:="管理画面を使う権限がありません"
Else 
	$lock:=ELC_S_Lock
	Use ($lock)
		$file:=ELC_S_Root.file("clients.json")
		$clients:=ELC_S_ReadClients
		OB REMOVE:C1226($clients; $machineName)
		ELC_S_WriteJSON($file; $clients)
	End use 
	$result.ok:=Not:C34(ELC_ErrHappened)
	If (Not:C34($result.ok))
		$result.error:=ELC_ErrText
	End if 
End if 
