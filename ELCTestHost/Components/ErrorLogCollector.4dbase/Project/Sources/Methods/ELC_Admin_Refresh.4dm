//%attributes = {"invisible":true,"lang":"en"}
// [管理画面] 一覧を読み直す。選んでいた行は、できるだけ選び直す。
var $result; $client; $item : Object
var $pos : Integer

ELC_ErrReset
$result:=ELC_Obj(ELC_Srv_AdminList)
If (ELC_ErrHappened | Not:C34(Bool:C1537($result.ok)))
	Form:C1466.status:="読み込みに失敗しました: "+ELC_ErrText+ELC_Str($result.error)
Else 
	For each ($client; $result.clients)
		$client.targetLabel:=Choose:C955(Bool:C1537($client.debugTarget); "対象"; "")
		// 記録中かどうかは、接続中のクライアントだけ表示する（切断済みなら前回の状態が残っているだけ）
		$client.debugLabel:=Choose:C955(Bool:C1537($client.debugActive) & Bool:C1537($client.online); "記録中"; "")
		$client.onlineLabel:=Choose:C955(Bool:C1537($client.online); "接続中"; "")
		$client.sessionStartLabel:=ELC_Str($client.sessionStartedAt)
		// 終了日時: 接続中なら「接続中」。切断済みなら、クライアントからの最後の通信の日時
		// （終了時には通信しない仕様のため、誤差は送信間隔以内）
		If (Bool:C1537($client.online))
			$client.sessionEndLabel:="接続中"
		Else 
			$client.sessionEndLabel:=ELC_Str($client.lastSeen)
		End if 
		$client.errorCount:=Num:C11($client.errorCount)
	End for each 
	For each ($item; $result.collected)
		$item.logLabel:=Choose:C955(Bool:C1537($item.snapshotDone); "回収済み"; "未完了")
	End for each 
	Form:C1466.clients:=$result.clients
	Form:C1466.collected:=$result.collected
	Form:C1466.rootPath:=ELC_Str($result.rootPath)
	Form:C1466.status:="最終更新: "+ELC_Str($result.serverTime)+"（サーバーの保存先: "+Form:C1466.rootPath+"）"
	
	// 選んでいた行を選び直す
	Form:C1466.curClient:=Null:C1517
	If (ELC_Str(Form:C1466.selMachine)#"")
		$pos:=Form:C1466.clients.extract("machineName").indexOf(Form:C1466.selMachine)
		If ($pos>=0)
			LISTBOX SELECT ROW:C912(*; "lbClients"; $pos+1; lk replace selection:K53:1)
			Form:C1466.curClient:=Form:C1466.clients[$pos]
		End if 
	End if 
	Form:C1466.curCollected:=Null:C1517
	Form:C1466.selCollected:=New collection:C1472
	If (ELC_Str(Form:C1466.selFolder)#"")
		$pos:=Form:C1466.collected.extract("folder").indexOf(Form:C1466.selFolder)
		If ($pos>=0)
			LISTBOX SELECT ROW:C912(*; "lbCollected"; $pos+1; lk replace selection:K53:1)
			Form:C1466.curCollected:=Form:C1466.collected[$pos]
			Form:C1466.selCollected:=New collection:C1472(Form:C1466.curCollected)
		End if 
	End if 
End if 
// 選択状態に合わせて、ボタンの有効・無効を切り替える
ELC_Admin_UpdateButtons
