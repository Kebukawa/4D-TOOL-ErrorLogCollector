//%attributes = {"invisible":true}
// ELC_ErrReset のあとにコンポーネント内で起きたエラーを、すべて文字列で返す
#DECLARE() -> $text : Text

$text:=""
Case of 
	: (ELC_errList#Null)
		If (ELC_errList.length>0)
			$text:=JSON Stringify(ELC_errList)
		End if
	: (ELC_lastErr#Null)
		$text:=JSON Stringify(ELC_lastErr)
End case 
