//%attributes = {"invisible":true,"lang":"en"}
// clients.json の1台分を更新する（呼び出し側で Use(ELC_S_Lock) の中から呼ぶこと）。
// $changes の各プロパティを上書きし、更新後の1台分を返す。
#DECLARE($machineName : Text; $changes : Object)->$client : Object

var $file : 4D:C1709.File
var $clients : Object
var $key : Text

$file:=ELC_S_Root.file("clients.json")
$clients:=ELC_S_ReadClients
$client:=$clients[$machineName]
If ($client=Null:C1517)
	$client:=New object:C1471("machineName"; $machineName; "debugTarget"; False:C215; "addedBy"; ""; "errorCount"; 0; "firstSeen"; ELC_Now)
End if 
If ($changes#Null:C1517)
	For each ($key; $changes)
		$client[$key]:=$changes[$key]
	End for each 
End if 
$clients[$machineName]:=$client
ELC_S_WriteJSON($file; $clients)
