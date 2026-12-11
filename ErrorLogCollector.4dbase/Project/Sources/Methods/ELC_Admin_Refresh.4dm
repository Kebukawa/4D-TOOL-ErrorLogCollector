//%attributes = {"invisible":true}
// [管理画面] 一覧を読み直す。選んでいた行は、できるだけ選び直す。
var $result; $client; $item : Object
var $pos : Integer

ELC_ErrReset
$result:=ELC_Obj(ELC_Srv_AdminList)
If (ELC_ErrHappened | Not(Bool($result.ok)))
	Form.status:="読み込みに失敗しました: "+ELC_ErrText+ELC_Str($result.error)
Else
	For each ($client; $result.clients)
		$client.targetLabel:=Choose(Bool($client.debugTarget); "対象"; "")
		// 記録中かどうかは、接続中のクライアントだけ表示する（切断済みなら前回の状態が残っているだけ）
		$client.debugLabel:=Choose(Bool($client.debugActive) & Bool($client.online); "記録中"; "")
		$client.onlineLabel:=Choose(Bool($client.online); "接続中"; "")
		$client.sessionStartLabel:=ELC_Str($client.sessionStartedAt)
		// 終了日時: 接続中なら「接続中」。切断済みなら、クライアントからの最後の通信の日時
		// （終了時には通信しない仕様のため、誤差は送信間隔以内）
		If (Bool($client.online))
			$client.sessionEndLabel:="接続中"
		Else
			$client.sessionEndLabel:=ELC_Str($client.lastSeen)
		End if
		$client.errorCount:=Num($client.errorCount)
	End for each
	For each ($item; $result.collected)
		$item.logLabel:=Choose(Bool($item.snapshotDone); "回収済み"; "未完了")
	End for each
	Form.clients:=$result.clients
	Form.collected:=$result.collected
	Form.rootPath:=ELC_Str($result.rootPath)
	Form.status:="最終更新: "+ELC_Str($result.serverTime)+"（サーバーの保存先: "+Form.rootPath+"）"
	
	// 選んでいた行を選び直す
	Form.curClient:=Null
	If (ELC_Str(Form.selMachine)#"")
		$pos:=Form.clients.extract("machineName").indexOf(Form.selMachine)
		If ($pos>=0)
			LISTBOX SELECT ROW(*; "lbClients"; $pos+1; lk replace selection)
			Form.curClient:=Form.clients[$pos]
		End if
	End if
	Form.curCollected:=Null
	Form.selCollected:=New collection
	If (ELC_Str(Form.selFolder)#"")
		$pos:=Form.collected.extract("folder").indexOf(Form.selFolder)
		If ($pos>=0)
			LISTBOX SELECT ROW(*; "lbCollected"; $pos+1; lk replace selection)
			Form.curCollected:=Form.collected[$pos]
			Form.selCollected:=New collection(Form.curCollected)
		End if
	End if
End if
// 選択状態に合わせて、ボタンの有効・無効を切り替える
ELC_Admin_UpdateButtons
