//%attributes = {"invisible":true}
// 回収フォルダ名（yyyyMMdd_HHmmss_IP[_n]）として正しいかを返す
#DECLARE($name : Text) -> $valid : Boolean

$valid:=Match regex("^[0-9]{8}_[0-9]{6}_[A-Za-z0-9-]+(_[0-9]+)?$"; $name)
