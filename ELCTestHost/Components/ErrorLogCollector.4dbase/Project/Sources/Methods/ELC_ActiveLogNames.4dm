//%attributes = {"invisible":true}
// 4Dが今書き込んでいるログファイルの名前を返す（それ以外は閉じたファイル）。
// 記録が有効な種類ごとに、連番が一番大きいファイルを書き込み中とみなす。
#DECLARE() -> $names : Collection

var $file : 4D.File
var $prefix; $best : Text
var $bestSeq : Integer
var $prefixes : Collection

$names:=New collection
$prefixes:=New collection
If (Get database parameter(Diagnostic log recording)#0)
	$prefixes.push("4DDiagnosticLog")
End if
If (Get database parameter(Debug log recording)#0)
	$prefixes.push("4DDebugLog")
End if

For each ($prefix; $prefixes)
	$best:=""
	$bestSeq:=-1
	For each ($file; ELC_LogFiles(ELC_LogsFolder))
		If (Position($prefix; $file.fullName)=1)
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
