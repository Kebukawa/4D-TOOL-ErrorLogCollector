//%attributes = {"invisible":true,"shared":true,"lang":"en"}
// 対象データベースに ErrorLogCollector がインストールされているかを返す（判定はサーバー上で行う: ELC_Srv_IsInstalled）。
// On Startup に ELC_Install のブロックがあり、メソッド ELC_HostErrorHandler があればインストール済みとみなす。
// （インストール直後は、再起動するまでログの収集は始まらない。動いているかは ELC_Status の started で分かる）
#DECLARE()->$installed : Boolean

ELC_ErrReset
$installed:=ELC_Srv_IsInstalled
If (ELC_ErrHappened)
	$installed:=False:C215
End if 
