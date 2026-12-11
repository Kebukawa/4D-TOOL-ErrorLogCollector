//%attributes = {"invisible":true,"lang":"en"}
// 4Dが今書き込んでいるログファイルの名前を返す（それ以外は閉じたファイル）。
// 記録が有効な種類ごとに、連番が一番大きいファイルを書き込み中とみなす。
#DECLARE()->$names : Collection

var $file : 4D:C1709.File
var $prefix; $best : Text
var $bestSeq : Integer
var $prefixes : Collection

$names:=New collection:C1472
$prefixes:=New collection:C1472
If (Get database parameter:C643(Diagnostic log recording:K37:69)#0)
	$prefixes.push("4DDiagnosticLog")
End if 
If (Get database parameter:C643(Debug log recording:K37:34)#0)
	$prefixes.push("4DDebugLog")
End if 

For each ($prefix; $prefixes)
	$best:=""
	$bestSeq:=-1
	For each ($file; ELC_LogFiles(ELC_LogsFolder))
		If (Position:C15($prefix; $file.fullName)=1)
			If (ELC_LogSeq($file.fullName)>$bestSeq)
				$bestSeq:=ELC_LogSeq($file.fullName)
				$best:=$file.fullName
			End if 
		End if 
	End for each 
	If ($best#"")
		$names.push($best)
	End if 
End for each 
