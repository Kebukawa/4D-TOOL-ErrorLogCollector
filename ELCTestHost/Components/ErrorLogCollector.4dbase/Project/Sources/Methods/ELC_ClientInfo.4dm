//%attributes = {"invisible":true,"lang":"en"}
// このクライアントの情報（ユーザー、マシン、4Dのバージョン、環境など）を返す
#DECLARE()->$info : Object

var $build : Integer
var $version : Text

$version:=Application version:C493($build)
$info:=New object:C1471
$info.user:=Current user:C182
$info.machine:=Current machine:C483
$info.systemUser:=Current system user:C484
$info.applicationType:=Application type:C494
$info.version:=$version
$info.build:=$build
$info.hostCompiled:=Is compiled mode:C492(*)
$info.structure:=Structure file:C489(*)
$info.componentVersion:=ELC_Version
$info.env:=ELC_ClientEnv
