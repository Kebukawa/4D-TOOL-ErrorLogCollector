//%attributes = {"invisible":true,"executedOnServer":true}
// [サーバー上で実行] 受信用の作業領域（sessions）のうち、どのマシンの最新セッションでもなく、
// 回収の終わっていないエラーもないものを削除する
#DECLARE() -> $result : Object

var $clients; $lock : Object
var $key : Text
var $keep : Collection
var $folder : 4D.Folder

ELC_ErrReset
$result:=New object("ok"; False; "error"; ""; "count"; 0)
If (Not(ELC_S_AdminAllowed))
	$result.error:="管理画面を使う権限がありません"
Else
	$lock:=ELC_S_Lock
	Use ($lock)
		$clients:=ELC_S_ReadClients
		$keep:=New collection
		For each ($key; $clients)
			$keep.push(ELC_Str($clients[$key].lastSessionId))
		End for each
		For each ($folder; ELC_S_SubFolder("sessions").folders())
			If (($keep.indexOf($folder.fullName)<0) && Not(ELC_S_HasIncomplete($folder.fullName)))
				$folder.delete(Delete with contents)
				$result.count:=$result.count+1
			End if
		End for each
	End use
	$result.ok:=Not(ELC_ErrHappened)
	If (Not($result.ok))
		$result.error:=ELC_ErrText
	End if
End if
