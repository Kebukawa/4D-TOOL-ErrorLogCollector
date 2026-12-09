//%attributes = {"invisible":true}
// ログファイル名の連番を返す（4DDiagnosticLog_12.txt → 12、番号なしは 0）
#DECLARE($name : Text) -> $seq : Integer

var $base : Text
var $pos : Integer

$seq:=0
$base:=Replace string($name; ".txt"; "")
$pos:=Position("_"; $base)
If ($pos>0)
	$seq:=Num(Substring($base; $pos+1))
End if
