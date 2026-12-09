//%attributes = {"invisible":true,"executedOnServer":true}
// [サーバー上で実行] 管理画面から、回収フォルダを削除する
#DECLARE($names : Collection) -> $result : Object

var $name : Text
var $folder : 4D.Folder

ELC_ErrReset
$result:=New object("ok"; False; "error"; ""; "count"; 0)
If (Not(ELC_S_AdminAllowed))
	$result.error:="管理画面を使う権限がありません"
Else
	For each ($name; $names)
		If (ELC_IsCollectedName($name))
			$folder:=ELC_S_SubFolder("collected").folder($name)
			If ($folder.exists)
				$folder.delete(Delete with contents)
				$result.count:=$result.count+1
			End if
		End if
	End for each
	$result.ok:=Not(ELC_ErrHappened)
	If (Not($result.ok))
		$result.error:=ELC_ErrText
	End if
End if
