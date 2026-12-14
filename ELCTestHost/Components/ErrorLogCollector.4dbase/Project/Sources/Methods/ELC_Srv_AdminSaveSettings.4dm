//%attributes = {"invisible":true,"executedOnServer":true,"lang":"en"}
// [サーバー上で実行] 管理画面から設定を保存する（値を確かめてから保存）
#DECLARE($input : Object)->$result : Object

var $settings; $lock : Object
var $level : Text
var $value; $interval; $chunk : Integer

ELC_ErrReset
$result:=New object:C1471("ok"; False:C215; "error"; "")
If (Not:C34(ELC_S_AdminAllowed))
	$result.error:="管理画面を使う権限がありません"
Else 
	$settings:=ELC_S_Settings
	$interval:=Num:C11($input.intervalSec)
	$level:=ELC_Str($input.diagLevel)
	$value:=Num:C11($input.debugLogValue)
	$chunk:=Num:C11($input.chunkKB)
	Case of 
		: ($interval<10)
			$result.error:="送信間隔は10秒以上にしてください"
		: (New collection:C1472("error"; "warn"; "info"; "debug"; "trace").indexOf($level)<0)
			$result.error:="診断ログのレベルは error / warn / info / debug / trace のどれかにしてください"
		: ($value<1)
			$result.error:="デバッグログの値は1以上にしてください"
		: ((($value\8)%2)=1)
			$result.error:="デバッグログの値に8（即時書き込みの停止）は使えません"
		: (($chunk<64) | ($chunk>8192))
			$result.error:="送信の単位は64〜8192 KBにしてください"
		Else 
			$settings.intervalSec:=$interval
			$settings.diagLevel:=$level
			$settings.debugLogValue:=$value
			$settings.chunkKB:=$chunk
			$settings.adminGroup:=ELC_Str($input.adminGroup)
			$lock:=ELC_S_Lock
			Use ($lock)
				ELC_S_WriteJSON(ELC_S_Root.file("settings.json"); $settings)
			End use 
			$result.ok:=Not:C34(ELC_ErrHappened)
			If (Not:C34($result.ok))
				$result.error:=ELC_ErrText
			End if 
	End case 
End if 
