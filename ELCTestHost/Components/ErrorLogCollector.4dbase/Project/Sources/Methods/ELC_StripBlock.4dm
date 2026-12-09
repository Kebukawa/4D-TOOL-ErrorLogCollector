//%attributes = {"invisible":true}
// コードから、ELC_Install が挿入したブロック（BEGIN〜END の行）を取り除く。
// 旧版（SyntaxErrorCollector）が挿入したブロックも取り除く。
// 改行は CR にそろえる。
#DECLARE($code : Text) -> $result : Text

var $lines; $kept : Collection
var $line : Text
var $inBlock : Boolean

$code:=Replace string($code; Char(Carriage return)+Char(Line feed); Char(Carriage return))
$code:=Replace string($code; Char(Line feed); Char(Carriage return))
$lines:=Split string($code; Char(Carriage return))
$kept:=New collection
$inBlock:=False
For each ($line; $lines)
	Case of 
		: (Position(">>> ErrorLogCollector BEGIN"; $line)>0)
			$inBlock:=True
		: (Position("<<< ErrorLogCollector END"; $line)>0)
			$inBlock:=False
		: (Position(">>> SyntaxErrorCollector BEGIN"; $line)>0)  // 旧版
			$inBlock:=True
		: (Position("<<< SyntaxErrorCollector END"; $line)>0)  // 旧版
			$inBlock:=False
		: (Not($inBlock))
			$kept.push($line)
	End case 
End for each
$result:=$kept.join(Char(Carriage return))
