//%attributes = {"invisible":true,"lang":"en"}
// [管理画面] 選んでいる回収フォルダの error.json と meta.json を表示する
// 複数のエラーを並べて比べられるように、DIALOG の * でモードレスのウィンドウに表示する。
// ウィンドウは管理画面と同じプロセスで開くので、管理画面を閉じてプロセスが終わると、4D が自動で閉じる。
// 同じフォルダのウィンドウが開いていれば、新しく開かずに、そのウィンドウを最前面にする（ウィンドウのタイトルがフォルダ名）。
var $name; $text : Text
var $form : Object
var $window; $found; $count; $offset; $i; $left; $top; $right; $bottom : Integer
ARRAY LONGINT:C221($windows; 0)

// 行を選んでいないときはボタンが無効になっている（空行のダブルクリックでは何もしない）
If (Form:C1466.curCollected#Null:C1517)
	$name:=ELC_Str(Form:C1466.curCollected.folder)
	
	// 管理画面のプロセスで開いているエラー内容のウィンドウを探す
	$found:=0
	$count:=0
	WINDOW LIST:C442($windows)
	For ($i; 1; Size of array:C274($windows))
		If (Window process:C446($windows{$i})=Current process:C322)
			If ($windows{$i}#Current form window:C827)  // 管理画面のウィンドウは除く
				$count:=$count+1
				If (Get window title:C450($windows{$i})=$name)
					$found:=$windows{$i}
				End if 
			End if 
		End if 
	End for 
	
	If ($found#0)
		// 同じプロセスの中の特定のウィンドウは BRING TO FRONT では前に出せないので、SET WINDOW RECT（* なし）で最前面にする
		GET WINDOW RECT:C443($left; $top; $right; $bottom; $found)
		SET WINDOW RECT:C444($left; $top; $right; $bottom; $found)
	Else 
		ELC_ErrReset
		$text:="■ error.json"+Char:C90(Carriage return:K15:38)+ELC_Srv_AdminReadFile($name; "error.json")
		$text:=$text+Char:C90(Carriage return:K15:38)+Char:C90(Carriage return:K15:38)+"■ meta.json"+Char:C90(Carriage return:K15:38)+ELC_Srv_AdminReadFile($name; "meta.json")
		
		$form:=New object:C1471("title"; $name; "text"; $text)
		$window:=Open form window:C675("ELC_TextView"; Plain form window:K39:10; Horizontally centered:K39:1; Vertically centered:K39:4)
		// 開いているウィンドウとぴったり重ならないように、少しずつずらす
		If ($count>0)
			$offset:=24*($count%10)
			GET WINDOW RECT:C443($left; $top; $right; $bottom; $window)
			SET WINDOW RECT:C444($left+$offset; $top+$offset; $right+$offset; $bottom+$offset; $window)
		End if 
		SET WINDOW TITLE:C213($name; $window)
		DIALOG:C40("ELC_TextView"; $form; *)
	End if 
End if 
