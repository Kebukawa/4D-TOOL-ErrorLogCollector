//%attributes = {"invisible":true,"lang":"en"}
// サーバー上で実行中のこのプロセスに対応するクライアントの情報（マシン名・IP など）を返す。
// 「サーバー上で実行」メソッドの中から呼ぶ。スタンドアロンでは自分のマシンの情報を返す。
#DECLARE()->$identity : Object

var $activity; $item; $session : Object
var $number : Integer
var $sessionID : Text

$identity:=New object:C1471("machineName"; ""; "ip"; ""; "userName"; ""; "systemUserName"; "")
$session:=Null:C1517
$sessionID:=""

If (Application type:C494=4D Server:K5:6)
	$activity:=Get process activity:C1495
	$number:=Current process:C322
	If ($activity.processes#Null:C1517)
		For each ($item; $activity.processes)
			If (Num:C11($item.number)=$number)
				If ($item.session#Null:C1517)
					$session:=$item.session
				Else 
					$sessionID:=ELC_Str($item.sessionID)
				End if 
			End if 
		End for each 
	End if 
	If (($session=Null:C1517) && ($sessionID#"") && ($activity.sessions#Null:C1517))
		For each ($item; $activity.sessions)
			If (ELC_Str($item.ID)=$sessionID)
				$session:=$item
			End if 
		End for each 
	End if 
	If ($session#Null:C1517)
		$identity.machineName:=ELC_Str($session.machineName)
		$identity.ip:=ELC_Str($session.IPAddress)
		$identity.userName:=ELC_Str($session.userName)
		$identity.systemUserName:=ELC_Str($session.systemUserName)
	End if 
Else 
	$identity.machineName:=Current machine:C483
	$identity.ip:="local"
	$identity.userName:=Current user:C182
	$identity.systemUserName:=Current system user:C484
End if 

If ($identity.machineName="")
	$identity.machineName:="unknown"
End if 
If ($identity.ip="")
	$identity.ip:="unknown"
End if 
