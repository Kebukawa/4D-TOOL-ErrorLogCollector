//%attributes = {"invisible":true,"lang":"en"}
// 現在サーバーに接続しているマシン名の一覧を返す
#DECLARE()->$machines : Collection

var $activity; $item : Object

$machines:=New collection:C1472
If (Application type:C494=4D Server:K5:6)
	$activity:=Get process activity:C1495(Sessions only:K5:36)
	If ($activity.sessions#Null:C1517)
		For each ($item; $activity.sessions)
			If (ELC_Str($item.type)="remote")
				$machines.push(ELC_Str($item.machineName))
			End if 
		End for each 
	End if 
Else 
	$machines.push(Current machine:C483)
End if 
