//%attributes = {"invisible":true}
// 現在のユーザーが管理操作をしてよいかを返す（サーバー側で確認する）
#DECLARE() -> $allowed : Boolean

var $group : Text

$group:=ELC_Str(ELC_S_Settings.adminGroup)
$allowed:=True
If ($group#"")
	$allowed:=User in group(Current user; $group)
End if
