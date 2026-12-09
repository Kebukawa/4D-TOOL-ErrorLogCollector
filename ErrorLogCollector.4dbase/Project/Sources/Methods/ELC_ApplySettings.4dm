//%attributes = {"invisible":true}
// サーバーから受け取った設定を Storage.ELC に反映する
#DECLARE($settings : Object)

var $value : Integer

If ($settings#Null)
	Use (Storage.ELC)
		If (Num($settings.intervalSec)>=10)
			Storage.ELC.intervalSec:=Num($settings.intervalSec)
		End if
		If (Num($settings.chunkKB)>=64)
			Storage.ELC.chunkSize:=Num($settings.chunkKB)*1024
		End if
		$value:=Num($settings.debugLogValue)
		If (($value>0) && ((($value\8)%2)=0))
			Storage.ELC.debugLogValue:=$value
		End if
		Storage.ELC.diagLevel:=ELC_Str($settings.diagLevel)
	End use
	ELC_ApplyDiagLevel(ELC_Str($settings.diagLevel))
End if
