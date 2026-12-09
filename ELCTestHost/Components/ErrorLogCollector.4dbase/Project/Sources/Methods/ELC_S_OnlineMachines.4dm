//%attributes = {"invisible":true}
// 現在サーバーに接続しているマシン名の一覧を返す
#DECLARE() -> $machines : Collection

var $activity; $item : Object

$machines:=New collection
If (Application type=4D Server)
	$activity:=Get process activity(Sessions only)
	If ($activity.sessions#Null)
		For each ($item; $activity.sessions)
			If (ELC_Str($item.type)="remote")
				$machines.push(ELC_Str($item.machineName))
			End if
		End for each
	End if
Else
	$machines.push(Current machine)
End if
