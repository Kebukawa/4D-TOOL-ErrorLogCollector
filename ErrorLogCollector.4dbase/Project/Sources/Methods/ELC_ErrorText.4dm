//%attributes = {"invisible":true}
// エラー情報から、ダイアログに表示する文字列（要約と詳細）を作る
#DECLARE($info : Object) -> $texts : Object

var $item : Object
var $summary; $details; $cr; $method : Text

$cr:=Char(Carriage return)
$method:=ELC_Str($info.errorMethod)
$summary:="エラーが発生しました。"
If ($method#"")
	$summary:="メソッド「"+$method+"」の "+ELC_Str($info.errorLine)+" 行目でエラーが発生しました。"
End if

$details:=""
If (Value type($info.errors)=Is collection)
	For each ($item; $info.errors)
		$details:=$details+"["+ELC_Str($item.errCode)+"] "+ELC_Str($item.message)
		If (ELC_Str($item.componentSignature)#"")
			$details:=$details+"（"+ELC_Str($item.componentSignature)+"）"
		End if
		$details:=$details+$cr
	End for each
End if
If ($details="")
	$details:="エラーコード: "+ELC_Str($info.errorCode)+$cr
End if
If (ELC_Str($info.errorFormula)#"")
	$details:=$details+$cr+"エラーになった式:"+$cr+ELC_Str($info.errorFormula)+$cr
End if
If (Value type($info.callChain)=Is collection)
	$details:=$details+$cr+"呼び出し経路:"+$cr
	For each ($item; $info.callChain)
		$details:=$details+"  "+ELC_Str($item.name)+"（"+ELC_Str($item.type)+"） "+ELC_Str($item.line)+" 行目"
		If (ELC_Str($item.database)#"")
			$details:=$details+" ["+ELC_Str($item.database)+"]"
		End if
		$details:=$details+$cr
	End for each
End if
If (ELC_Str($info.onErrCall)#"")
	$details:=$details+$cr+"ELC_OnErrCall で指定されたメソッド「"+ELC_Str($info.onErrCall)+"」を実行しました（ダイアログは表示していません）。"+$cr
End if
$details:=$details+$cr+"プロセス: "+ELC_Str($info.processName)+"（"+ELC_Str($info.processNumber)+"）"+$cr
$details:=$details+"日時: "+ELC_Str($info.clientTime)+$cr

$texts:=New object("summary"; $summary; "details"; $details)
