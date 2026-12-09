//%attributes = {"invisible":true,"executedOnServer":true}
// [サーバー上で実行] サーバー上の対象データベースのコードを見て、インストールされているかを返す（ELC_IsInstalled から呼ばれる）。
// リモートクライアントの手元のプロジェクトは、接続し直すまで古いままのため、サーバー上で判定する。
#DECLARE() -> $installed : Boolean

var $code : Text
ARRAY TEXT($paths; 0)

ELC_ErrReset
$code:=""
METHOD GET CODE("[databaseMethod]/onStartup"; $code; 0; *)
METHOD GET PATHS(Path project method; $paths; *)
$installed:=(Position(">>> ErrorLogCollector BEGIN"; $code)>0) & (Find in array($paths; "ELC_HostErrorHandler")>0)
If (ELC_ErrHappened)
	$installed:=False
End if
