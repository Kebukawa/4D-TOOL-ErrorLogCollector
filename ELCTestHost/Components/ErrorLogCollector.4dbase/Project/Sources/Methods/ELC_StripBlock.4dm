//%attributes = {"invisible":true,"lang":"en"}
// コードから、ELC_Install が挿入したブロック（BEGIN〜END の行）を取り除く。
// 旧版（SyntaxErrorCollector）が挿入したブロックも取り除く。
// 改行は CR にそろえる。
#DECLARE($code : Text)->$result : Text

var $lines; $kept : Collection
var $line : Text
var $inBlock : Boolean

$code:=Replace string:C233($code; Char:C90(Carriage return:K15:38)+Char:C90(Line feed:K15:40); Char:C90(Carriage return:K15:38))
$code:=Replace string:C233($code; Char:C90(Line feed:K15:40); Char:C90(Carriage return:K15:38))
$lines:=Split string:C1554($code; Char:C90(Carriage return:K15:38))
$kept:=New collection:C1472
$inBlock:=False:C215
For each ($line; $lines)
	Case of 
		: (Position:C15(">>> ErrorLogCollector BEGIN"; $line)>0)
			$inBlock:=True:C214
		: (Position:C15("<<< ErrorLogCollector END"; $line)>0)
			$inBlock:=False:C215
		: (Position:C15(">>> SyntaxErrorCollector BEGIN"; $line)>0)  // 旧版
			$inBlock:=True:C214
		: (Position:C15("<<< SyntaxErrorCollector END"; $line)>0)  // 旧版
			$inBlock:=False:C215
		: (Not:C34($inBlock))
			$kept.push($line)
	End case 
End for each 
$result:=$kept.join(Char:C90(Carriage return:K15:38))
