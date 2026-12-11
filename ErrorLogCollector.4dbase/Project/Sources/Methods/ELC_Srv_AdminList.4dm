//%attributes = {"invisible":true,"executedOnServer":true,"lang":"en"}
// [サーバー上で実行] 管理画面用に、クライアントの一覧・回収したエラーの一覧・設定を返す
#DECLARE()->$result : Object

var $clients; $client; $meta; $error; $item; $lock : Object
var $key; $message : Text
var $online; $list; $collectedList : Collection
var $folder : 4D:C1709.Folder

ELC_ErrReset
$result:=New object:C1471("ok"; False:C215; "error"; "")
If (Not:C34(ELC_S_AdminAllowed))
	$result.error:="管理画面を使う権限がありません"
Else 
	$online:=ELC_S_OnlineMachines
	$lock:=ELC_S_Lock
	Use ($lock)
		$clients:=ELC_S_ReadClients
	End use 
	$list:=New collection:C1472
	For each ($key; $clients)
		$client:=$clients[$key]
		$client.online:=($online.indexOf($key)>=0)
		$list.push($client)
	End for each 
	// 過去に接続したクライアントも含め、最後のセッションの開始日時が新しい順に並べる
	$result.clients:=$list.orderBy("sessionStartedAt desc, machineName asc")
	
	$collectedList:=New collection:C1472
	For each ($folder; ELC_S_SubFolder("collected").folders())
		If (ELC_IsCollectedName($folder.fullName))
			$meta:=ELC_S_ReadJSON($folder.file("meta.json"))
			$error:=ELC_S_ReadJSON($folder.file("error.json"))
			$message:=""
			If (Value type:C1509($error.errors)=Is collection:K8:32)
				If ($error.errors.length>0)
					$item:=$error.errors[0]
					$message:="["+ELC_Str($item.errCode)+"] "+ELC_Str($item.message)
				End if 
			End if 
			$meta.folder:=$folder.fullName
			$meta.message:=$message
			$meta.errorMethod:=ELC_Str($error.errorMethod)
			$meta.errorLine:=ELC_Str($error.errorLine)
			$collectedList.push($meta)
		End if 
	End for each 
	$result.collected:=$collectedList.orderBy("folder desc")
	$result.settings:=ELC_S_Settings
	$result.rootPath:=ELC_S_Root.platformPath
	$result.serverTime:=ELC_Now
	$result.ok:=Not:C34(ELC_ErrHappened)
	If (Not:C34($result.ok))
		$result.error:=ELC_ErrText
	End if 
End if 
