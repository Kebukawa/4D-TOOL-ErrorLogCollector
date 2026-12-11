//%attributes = {"invisible":true,"executedOnServer":true,"lang":"en"}
// [サーバー上で実行] 設定と、現在のユーザーが管理画面を使えるかを返す
#DECLARE()->$result : Object

ELC_ErrReset
$result:=New object:C1471
$result.settings:=ELC_S_Settings
$result.adminAllowed:=ELC_S_AdminAllowed
$result.ok:=Not:C34(ELC_ErrHappened)
