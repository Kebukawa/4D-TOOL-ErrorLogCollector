//%attributes = {"invisible":true,"lang":"en"}
// コードからコメントを取り除く（// から行末まで、/* 〜 */）。
// 文字列（"…"）の中の // や /* はコメントとして扱わない。
// ELC_Srv_InstallCode で ON ERR CALL を探す前に使い、コメントアウトした箇所を数えないようにする。
// 行末のコメントを取り除いても改行は残す。/* 〜 */ は空白1文字に置き換える。
#DECLARE($code : Text)->$result : Text

var $i; $len; $segStart; $end; $endCR; $endLF : Integer
var $c; $next : Text
var $inString : Boolean

$len:=Length:C16($code)
$result:=""
$segStart:=1
$inString:=False:C215
$i:=1
While ($i<=$len)
	$c:=$code[[$i]]
	If ($inString)
		Case of 
			: ($c="\\")  // エスケープ（\" など）。次の1文字を飛ばす
				$i:=$i+1
			: ($c="\"")
				$inString:=False:C215
			: (($c=Char:C90(Carriage return:K15:38)) | ($c=Char:C90(Line feed:K15:40)))  // 閉じていない文字列は行末まで
				$inString:=False:C215
		End case 
	Else 
		If ($i<$len)
			$next:=$code[[$i+1]]
		Else 
			$next:=""
		End if 
		Case of 
			: ($c="\"")
				$inString:=True:C214
			: (($c="/") & ($next="/"))  // 行末までのコメント（改行は残す）
				$result:=$result+Substring:C12($code; $segStart; $i-$segStart)
				$endCR:=Position:C15(Char:C90(Carriage return:K15:38); $code; $i)
				$endLF:=Position:C15(Char:C90(Line feed:K15:40); $code; $i)
				Case of 
					: (($endCR=0) & ($endLF=0))
						$end:=$len+1
					: ($endCR=0)
						$end:=$endLF
					: ($endLF=0)
						$end:=$endCR
					: ($endCR<$endLF)
						$end:=$endCR
					Else 
						$end:=$endLF
				End case 
				$segStart:=$end
				$i:=$end-1
			: (($c="/") & ($next="*"))  // /* 〜 */ のコメント
				$result:=$result+Substring:C12($code; $segStart; $i-$segStart)+" "
				$end:=Position:C15("*/"; $code; $i+2)
				If ($end=0)
					$segStart:=$len+1
					$i:=$len
				Else 
					$segStart:=$end+2
					$i:=$end+1
				End if 
		End case 
	End if 
	$i:=$i+1
End while 
If ($segStart<=$len)
	$result:=$result+Substring:C12($code; $segStart)
End if 
