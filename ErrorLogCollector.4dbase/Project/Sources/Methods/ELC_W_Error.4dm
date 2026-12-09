//%attributes = {"invisible":true}
// [ワーカー ELC_Worker] エラーが起きたときの処理。
// エラー情報をサーバーに登録し、その時点までのログを送って、回収フォルダの一式を完成させる。
// このマシンでデバッグログをまだ記録していなければ、ここから記録を始める。
#DECLARE($info : Object)

var $register; $ship; $snapshot : Object
var $folder; $message : Text

ELC_ErrReset
$folder:=""
$message:=""
$register:=ELC_Srv_RegisterError(Storage.ELC.sessionId; $info)
$register:=ELC_Obj($register)
If (ELC_ErrHappened | Not(Bool($register.ok)))
	$message:="エラーの登録に失敗しました: "+ELC_ErrText+ELC_Str($register.error)
Else
	$folder:=ELC_Str($register.folder)
End if

ELC_DebugStart

$ship:=ELC_ShipCurrent
If (Not(Bool($ship.ok)))
	$message:=$message+" ログの送信に失敗しました: "+ELC_Str($ship.error)
End if

If (($folder#"") && Bool($ship.ok))
	ELC_ErrReset
	$snapshot:=ELC_Srv_Snapshot(Storage.ELC.sessionId; $folder)
	$snapshot:=ELC_Obj($snapshot)
	If (ELC_ErrHappened | Not(Bool($snapshot.ok)))
		$message:=$message+" 回収フォルダの作成に失敗しました: "+ELC_ErrText+ELC_Str($snapshot.error)
	End if
End if

Use (Storage.ELC)
	Storage.ELC.errorCount:=Num(Storage.ELC.errorCount)+1
	Storage.ELC.lastErrorFolder:=$folder
	Storage.ELC.lastErrorAt:=ELC_Now
	Storage.ELC.lastError:=$message
End use
