//%attributes = {"invisible":true}
// [管理画面] 選んでいる回収フォルダの error.json と meta.json を表示する
var $name; $text : Text

If (Form.curCollected=Null)
	ALERT("回収したエラーの一覧からフォルダを選んでください。")
Else
	$name:=ELC_Str(Form.curCollected.folder)
	ELC_ErrReset
	$text:="■ error.json"+Char(Carriage return)+ELC_Srv_AdminReadFile($name; "error.json")
	$text:=$text+Char(Carriage return)+Char(Carriage return)+"■ meta.json"+Char(Carriage return)+ELC_Srv_AdminReadFile($name; "meta.json")
	ELC_ShowText($name; $text)
End if
