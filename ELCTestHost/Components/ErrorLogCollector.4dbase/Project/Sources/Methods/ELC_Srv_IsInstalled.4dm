//%attributes = {"invisible":true,"executedOnServer":true,"lang":"en"}
// [サーバー上で実行] サーバー上の対象データベースのコードを見て、インストールされているかを返す（ELC_IsInstalled から呼ばれる）。
// リモートクライアントの手元のプロジェクトは、接続し直すまで古いままのため、サーバー上で判定する。
#DECLARE()->$installed : Boolean

var $code : Text
ARRAY TEXT:C222($paths; 0)

ELC_ErrReset
$code:=""
METHOD GET CODE:C1190("[databaseMethod]/onStartup"; $code; 0; *)
METHOD GET PATHS:C1163(Path project method:K72:1; $paths; *)
$installed:=(Position:C15(">>> ErrorLogCollector BEGIN"; $code)>0) & (Find in array:C230($paths; "ELC_HostErrorHandler")>0)
If (ELC_ErrHappened)
	$installed:=False:C215
End if 
