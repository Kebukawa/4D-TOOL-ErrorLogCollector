//%attributes = {"invisible":true,"lang":"en"}
// 設定（settings.json）を既定値と合わせて返す
#DECLARE()->$settings : Object

var $saved : Object
var $key : Text

$settings:=New object:C1471
$settings.intervalSec:=60  // 問い合わせと差分送信の間隔（秒）
$settings.diagLevel:="info"  // 診断ログのレベル: error / warn / info / debug / trace
$settings.debugLogValue:=6  // Debug log recording の値（2+4: 引数あり・タブ区切り）。8 のビットは使わない
$settings.chunkKB:=1024  // 1回に送る大きさ（KB）
$settings.adminGroup:=""  // 管理画面を使えるグループ（空なら制限なし）

$saved:=ELC_S_ReadJSON(ELC_S_Root.file("settings.json"))
For each ($key; $saved)
	$settings[$key]:=$saved[$key]
End for each 
