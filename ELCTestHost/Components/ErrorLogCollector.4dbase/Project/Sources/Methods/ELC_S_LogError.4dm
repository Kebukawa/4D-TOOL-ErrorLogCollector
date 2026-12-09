//%attributes = {"invisible":true}
// [サーバー側] コンポーネント内のエラーを、保存先の errors フォルダに1件1ファイルで書き出す（調査用）。
// ELC_ComponentErr から呼ばれる。ここでエラーが起きても、もう一度は書き出さない。
#DECLARE($error : Object)

var $folder : 4D.Folder
var $entry : Object

// このプロセスで ELC_ErrReset がまだ呼ばれていないこともあるので、未定義かどうかを先に確かめる
If (Undefined(ELC_inErrLog))
	ELC_inErrLog:=False
End if
If (Not(ELC_inErrLog))
	ELC_inErrLog:=True
	$entry:=OB Copy($error)
	$entry.at:=ELC_Now
	$entry.process:=Current process
	$folder:=Folder(fk database folder; *).folder("ErrorLogCollector").folder("errors")
	If (Not($folder.exists))
		$folder.create()
	End if
	$folder.file(ELC_Stamp+"_"+Generate UUID+".json").setText(JSON Stringify($entry; *))
	ELC_inErrLog:=False
End if
