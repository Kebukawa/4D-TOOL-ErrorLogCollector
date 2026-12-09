//%attributes = {"invisible":true}
// [テスト用ダイアログ] インストール状態に合わせて、インストール／アンインストールのボタンを切り替える
var $installed; $running : Boolean
var $status : Object

$installed:=ELC_IsInstalled
$status:=ELC_Status
$running:=Bool($status.started)

OBJECT SET VISIBLE(*; "bInstall"; Not($installed))
OBJECT SET VISIBLE(*; "bUninstall"; $installed)

Case of 
	: ($installed && $running)
		Form.state:="状態: インストール済み（ログ収集は動いています）"
	: ($installed)
		Form.state:="状態: インストール済み（4Dを再起動すると、ログ収集が始まります）"
	: ($running)
		Form.state:="状態: アンインストール済み（4Dを再起動するまでは、ログ収集は動き続けます）"
	Else 
		Form.state:="状態: インストールされていません"
End case 
