//%attributes = {"invisible":true,"lang":"en"}
// ELC_ErrReset のあとにコンポーネント内で起きたエラーを、すべて文字列で返す
#DECLARE()->$text : Text

$text:=""
Case of 
	: (ELC_errList#Null:C1517)
		If (ELC_errList.length>0)
			$text:=JSON Stringify:C1217(ELC_errList)
		End if 
	: (ELC_lastErr#Null:C1517)
		$text:=JSON Stringify:C1217(ELC_lastErr)
End case 
