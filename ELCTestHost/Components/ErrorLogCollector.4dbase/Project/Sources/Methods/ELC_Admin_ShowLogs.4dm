//%attributes = {"invisible":true}
// [管理画面] 管理画面を実行しているクライアントの Logs フォルダを、OS のウィンドウで表示する
var $folder : 4D.Folder

If (Application type=4D Server)
	ALERT("この機能は、クライアントで管理画面を実行しているときだけ使えます。")
Else
	ELC_ErrReset
	$folder:=ELC_LogsFolder
	SHOW ON DISK($folder.platformPath; *)
	If (ELC_ErrHappened)
		ALERT("Logs フォルダを表示できませんでした。"+Char(Carriage return)+$folder.platformPath+Char(Carriage return)+ELC_ErrText)
	End if
End if
