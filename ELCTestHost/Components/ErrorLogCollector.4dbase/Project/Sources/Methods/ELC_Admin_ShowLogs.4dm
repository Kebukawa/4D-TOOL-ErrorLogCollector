//%attributes = {"invisible":true,"lang":"en"}
// [管理画面] 管理画面を実行しているクライアントの Logs フォルダを、OS のウィンドウで表示する
var $folder : 4D:C1709.Folder

If (Application type:C494=4D Server:K5:6)
	ALERT:C41("この機能は、クライアントで管理画面を実行しているときだけ使えます。")
Else 
	ELC_ErrReset
	$folder:=ELC_LogsFolder
	SHOW ON DISK:C922($folder.platformPath; *)
	If (ELC_ErrHappened)
		ALERT:C41("Logs フォルダを表示できませんでした。"+Char:C90(Carriage return:K15:38)+$folder.platformPath+Char:C90(Carriage return:K15:38)+ELC_ErrText)
	End if 
End if 
