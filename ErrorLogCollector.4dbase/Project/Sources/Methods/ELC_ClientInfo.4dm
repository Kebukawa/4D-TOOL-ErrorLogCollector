//%attributes = {"invisible":true}
// このクライアントの情報（ユーザー、マシン、4Dのバージョン、環境など）を返す
#DECLARE() -> $info : Object

var $build : Integer
var $version : Text

$version:=Application version($build)
$info:=New object
$info.user:=Current user
$info.machine:=Current machine
$info.systemUser:=Current system user
$info.applicationType:=Application type
$info.version:=$version
$info.build:=$build
$info.hostCompiled:=Is compiled mode(*)
$info.structure:=Structure file(*)
$info.componentVersion:=ELC_Version
$info.env:=ELC_ClientEnv
