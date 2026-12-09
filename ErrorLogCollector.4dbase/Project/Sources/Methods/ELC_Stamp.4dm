//%attributes = {"invisible":true}
// 現在のローカル日時を "yyyyMMdd_HHmmss" で返す（フォルダ名用）
#DECLARE() -> $stamp : Text

$stamp:=ELC_Now
$stamp:=Replace string($stamp; "/"; "")
$stamp:=Replace string($stamp; ":"; "")
$stamp:=Replace string($stamp; " "; "_")
