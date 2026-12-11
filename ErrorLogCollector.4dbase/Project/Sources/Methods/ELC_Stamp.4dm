//%attributes = {"invisible":true,"lang":"en"}
// 現在のローカル日時を "yyyyMMdd_HHmmss" で返す（フォルダ名用）
#DECLARE()->$stamp : Text

$stamp:=ELC_Now
$stamp:=Replace string:C233($stamp; "/"; "")
$stamp:=Replace string:C233($stamp; ":"; "")
$stamp:=Replace string:C233($stamp; " "; "_")
