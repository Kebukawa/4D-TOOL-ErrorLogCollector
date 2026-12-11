//%attributes = {"invisible":true,"lang":"en"}
// 回収対象のログファイル名（4DDebugLog*.txt / 4DDiagnosticLog*.txt）かを返す
#DECLARE($name : Text)->$isLog : Boolean

$isLog:=Match regex:C1019("^4D(Debug|Diagnostic)Log[A-Za-z0-9_]*\\.txt$"; $name)
