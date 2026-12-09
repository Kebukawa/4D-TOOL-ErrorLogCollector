//%attributes = {"invisible":true}
// サーバー上で実行中のこのプロセスに対応するクライアントの情報（マシン名・IP など）を返す。
// 「サーバー上で実行」メソッドの中から呼ぶ。スタンドアロンでは自分のマシンの情報を返す。
#DECLARE() -> $identity : Object

var $activity; $item; $session : Object
var $number : Integer
var $sessionID : Text

$identity:=New object("machineName"; ""; "ip"; ""; "userName"; ""; "systemUserName"; "")
$session:=Null
$sessionID:=""

If (Application type=4D Server)
	$activity:=Get process activity
	$number:=Current process
	If ($activity.processes#Null)
		For each ($item; $activity.processes)
			If (Num($item.number)=$number)
				If ($item.session#Null)
					$session:=$item.session
				Else
					$sessionID:=ELC_Str($item.sessionID)
				End if
			End if
		End for each
	End if
	If (($session=Null) && ($sessionID#"") && ($activity.sessions#Null))
		For each ($item; $activity.sessions)
			If (ELC_Str($item.ID)=$sessionID)
				$session:=$item
			End if
		End for each
	End if
	If ($session#Null)
		$identity.machineName:=ELC_Str($session.machineName)
		$identity.ip:=ELC_Str($session.IPAddress)
		$identity.userName:=ELC_Str($session.userName)
		$identity.systemUserName:=ELC_Str($session.systemUserName)
	End if
Else
	$identity.machineName:=Current machine
	$identity.ip:="local"
	$identity.userName:=Current user
	$identity.systemUserName:=Current system user
End if

If ($identity.machineName="")
	$identity.machineName:="unknown"
End if
If ($identity.ip="")
	$identity.ip:="unknown"
End if
