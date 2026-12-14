//%attributes = {"invisible":true,"lang":"en"}
// ログファイル名の連番を返す（4DDiagnosticLog_12.txt → 12、番号なしは 0）
#DECLARE($name : Text)->$seq : Integer

var $base : Text
var $pos : Integer

$seq:=0
$base:=Replace string:C233($name; ".txt"; "")
$pos:=Position:C15("_"; $base)
If ($pos>0)
	$seq:=Num:C11(Substring:C12($base; $pos+1))
End if 
