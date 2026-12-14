//%attributes = {"invisible":true,"executedOnServer":true,"lang":"en"}
// [サーバー上で実行] 対象データベースのコードを書き換えて、ログ収集機能を組み込む（ELC_Install から呼ばれる）。
// リモートクライアントの手元のプロジェクト（.4DZ）は書き込めないため、サーバー上の本来のプロジェクトを書き換える。
// スタンドアロンの4Dでは、そのまま手元で実行される。
#DECLARE()->$result : Object

var $cr; $handler; $startup; $rest; $first; $block; $code : Text
var $lines; $found : Collection
var $i : Integer
var $oldHandler : Boolean
ARRAY TEXT:C222($paths; 0)
ARRAY TEXT:C222($codes; 0)

$cr:=Char:C90(Carriage return:K15:38)
$result:=New object:C1471("ok"; False:C215; "error"; ""; "found"; New collection:C1472; "oldHandler"; False:C215)

If (Is compiled mode:C492(*))
	$result.error:="対象データベースがコンパイルモードで動いているため、インストールできません。インタープリターで開いて実行してください。"
Else 
	ELC_ErrReset
	
	// 1. ホストのエラー処理メソッド
	$handler:="//%attributes = {\"invisible\":true}"+$cr
	$handler:=$handler+"// ErrorLogCollector がインストール時に作ったエラー処理メソッドです。手で編集しないでください。"+$cr
	$handler:=$handler+"// エラーの情報を集めて ErrorLogCollector に渡し、「中断」が選ばれたら処理を中断します。"+$cr
	$handler:=$handler+"// ELC_OnErrCall でメソッドが指定されていれば、ダイアログを出さずに、そのメソッドを実行します。"+$cr
	$handler:=$handler+$cr
	$handler:=$handler+"var $info : Object"+$cr
	$handler:=$handler+"var $abort : Boolean"+$cr
	$handler:=$handler+"var $trap : Text"+$cr
	$handler:=$handler+$cr
	$handler:=$handler+"$info:=New object"+$cr
	$handler:=$handler+"$info.handlerVersion:=2"+$cr
	$handler:=$handler+"$info.errorCode:=Error"+$cr
	$handler:=$handler+"$info.errorMethod:=Error method"+$cr
	$handler:=$handler+"$info.errorLine:=Error line"+$cr
	$handler:=$handler+"$info.errorFormula:=Error formula"+$cr
	$handler:=$handler+"$info.errors:=Last errors"+$cr
	$handler:=$handler+"$info.callChain:=Call chain"+$cr
	$handler:=$handler+"$abort:=ELC_OnHostError($info)"+$cr
	$handler:=$handler+$cr
	$handler:=$handler+"// ELC_OnErrCall で指定されたメソッドを実行する（そのメソッドの中のエラーでは、もう一度実行しない）"+$cr
	$handler:=$handler+"$trap:=ELC_TrapBegin"+$cr
	$handler:=$handler+"If ($trap#\"\")"+$cr
	$handler:=$handler+Char:C90(Tab:K15:37)+"Error:=$info.errorCode  // ON ERR CALL のメソッドと同じように Error を参照できるようにする"+$cr
	$handler:=$handler+Char:C90(Tab:K15:37)+"EXECUTE METHOD($trap)"+$cr
	$handler:=$handler+Char:C90(Tab:K15:37)+"ELC_TrapEnd"+$cr
	$handler:=$handler+"End if"+$cr
	$handler:=$handler+$cr
	$handler:=$handler+"If ($abort)"+$cr
	$handler:=$handler+Char:C90(Tab:K15:37)+"ABORT"+$cr
	$handler:=$handler+"End if"+$cr
	METHOD SET CODE:C1194("ELC_HostErrorHandler"; $handler; *)
	
	// 2. On Startup の先頭にブロックを挿入する
	$block:="// >>> ErrorLogCollector BEGIN（ELC_Install が挿入しました。手で編集しないでください）"+$cr
	$block:=$block+"ON ERR CALL(\"ELC_HostErrorHandler\"; ek global)"+$cr
	$block:=$block+"ELC_Start"+$cr
	$block:=$block+"// <<< ErrorLogCollector END"
	
	$startup:=""
	METHOD GET CODE:C1190("[databaseMethod]/onStartup"; $startup; 0; *)
	$rest:=ELC_StripBlock($startup)
	$first:=""
	$lines:=Split string:C1554($rest; $cr)
	If ($lines.length>0)
		If (Position:C15("//%attributes"; $lines[0])=1)
			$first:=$lines[0]
			$lines.remove(0)
			$rest:=$lines.join($cr)
		End if 
	End if 
	$code:=$block+$cr+$rest
	If ($first#"")
		$code:=$first+$cr+$code
	End if 
	METHOD SET CODE:C1194("[databaseMethod]/onStartup"; $code; *)
	
	// 3. ON ERR CALL を使っている箇所を探す（コメントの中は除く）
	METHOD GET PATHS:C1163(Path all objects:K72:16; $paths; *)
	$oldHandler:=(Find in array:C230($paths; "SEC_HostErrorHandler")>0)  // 旧版（SyntaxErrorCollector）が作ったメソッド
	METHOD GET CODE:C1190($paths; $codes; 0; *)
	$found:=New collection:C1472
	For ($i; 1; Size of array:C274($paths))
		Case of 
			: ($paths{$i}="ELC_HostErrorHandler")
			: ($paths{$i}="SEC_HostErrorHandler")
			: ($paths{$i}="[databaseMethod]/onStartup")
				If (Position:C15("ON ERR CALL"; ELC_StripComments(ELC_StripBlock($codes{$i})))>0)
					$found.push($paths{$i})
				End if 
			: (Position:C15("ON ERR CALL"; $codes{$i})=0)  // 先に絞り込む（コメントを取り除く処理は時間がかかるため）
			: (Position:C15("ON ERR CALL"; ELC_StripComments($codes{$i}))>0)  // コメントアウトした箇所は数えない
				$found.push($paths{$i})
		End case 
	End for 
	
	$result.found:=$found
	$result.oldHandler:=$oldHandler
	$result.ok:=Not:C34(ELC_ErrHappened)
	If (Not:C34($result.ok))
		$result.error:=ELC_ErrText
	End if 
End if 
