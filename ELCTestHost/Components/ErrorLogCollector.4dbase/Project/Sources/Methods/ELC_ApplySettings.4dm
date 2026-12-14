//%attributes = {"invisible":true,"lang":"en"}
// サーバーから受け取った設定を Storage.ELC に反映する
#DECLARE($settings : Object)

var $value : Integer

If ($settings#Null:C1517)
	Use (Storage:C1525.ELC)
		If (Num:C11($settings.intervalSec)>=10)
			Storage:C1525.ELC.intervalSec:=Num:C11($settings.intervalSec)
		End if 
		If (Num:C11($settings.chunkKB)>=64)
			Storage:C1525.ELC.chunkSize:=Num:C11($settings.chunkKB)*1024
		End if 
		$value:=Num:C11($settings.debugLogValue)
		If (($value>0) && ((($value\8)%2)=0))
			Storage:C1525.ELC.debugLogValue:=$value
		End if 
		Storage:C1525.ELC.diagLevel:=ELC_Str($settings.diagLevel)
	End use 
	ELC_ApplyDiagLevel(ELC_Str($settings.diagLevel))
End if 
