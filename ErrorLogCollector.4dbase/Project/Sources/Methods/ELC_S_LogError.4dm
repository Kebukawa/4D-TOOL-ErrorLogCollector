//%attributes = {"invisible":true,"lang":"en"}
// [サーバー側] コンポーネント内のエラーを、保存先の errors フォルダに1件1ファイルで書き出す（調査用）。
// ELC_ComponentErr から呼ばれる。ここでエラーが起きても、もう一度は書き出さない。
#DECLARE($error : Object)

var $folder : 4D:C1709.Folder
var $entry : Object

// このプロセスで ELC_ErrReset がまだ呼ばれていないこともあるので、未定義かどうかを先に確かめる
If (Undefined:C82(ELC_inErrLog))
	ELC_inErrLog:=False:C215
End if 
If (Not:C34(ELC_inErrLog))
	ELC_inErrLog:=True:C214
	$entry:=OB Copy:C1225($error)
	$entry.at:=ELC_Now
	$entry.process:=Current process:C322
	$folder:=Folder:C1567(fk database folder:K87:14; *).folder("ErrorLogCollector").folder("errors")
	If (Not:C34($folder.exists))
		$folder.create()
	End if 
	$folder.file(ELC_Stamp+"_"+Generate UUID:C1066+".json").setText(JSON Stringify:C1217($entry; *))
	ELC_inErrLog:=False:C215
End if 
