//%attributes = {"invisible":true}
// clients.json の1台分を更新する（呼び出し側で Use(ELC_S_Lock) の中から呼ぶこと）。
// $changes の各プロパティを上書きし、更新後の1台分を返す。
#DECLARE($machineName : Text; $changes : Object) -> $client : Object

var $file : 4D.File
var $clients : Object
var $key : Text

$file:=ELC_S_Root.file("clients.json")
$clients:=ELC_S_ReadClients
$client:=$clients[$machineName]
If ($client=Null)
	$client:=New object("machineName"; $machineName; "debugTarget"; False; "addedBy"; ""; "errorCount"; 0; "firstSeen"; ELC_Now)
End if
If ($changes#Null)
	For each ($key; $changes)
		$client[$key]:=$changes[$key]
	End for each
End if
$clients[$machineName]:=$client
ELC_S_WriteJSON($file; $clients)
