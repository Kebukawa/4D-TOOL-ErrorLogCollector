//%attributes = {"invisible":true,"lang":"en"}
// 現在のユーザーが管理操作をしてよいかを返す（サーバー側で確認する）
#DECLARE()->$allowed : Boolean

var $group : Text

$group:=ELC_Str(ELC_S_Settings.adminGroup)
$allowed:=True:C214
If ($group#"")
	$allowed:=User in group:C338(Current user:C182; $group)
End if 
