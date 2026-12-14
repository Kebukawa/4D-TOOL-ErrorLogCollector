//%attributes = {"shared":true,"lang":"en"}
// 管理画面を開く（管理用のクライアントで実行する）
var $process : Integer

$process:=New process:C317("ELC_AdminProcess"; 0; "ログ収集管理画面"; *)
If ($process>0)
	BRING TO FRONT:C326($process)
End if 
