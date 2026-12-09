//%attributes = {"invisible":true}
// このクライアントの環境（OS・ハードウェア、4Dの動作状況、言語、画面、タイムゾーン、メモリ、プロセス数）を返す。
// OS・ハードウェアの情報（Get system info）は取得に時間がかかることがあるので、最初に一度だけ取得して
// Storage.ELC.system に保存し、以後はそれを使う（ELC_Client_Startup のセッション登録時に取得される）。
// それ以外の情報は、呼ばれるたびにその時点の値を取得する。
// 日時は JSON Parse が日付型に変換しないよう、ISO 形式ではなく "yyyy/MM/dd HH:mm:ss" で書く。
#DECLARE() -> $env : Object

var $build; $count; $i; $left; $top; $right; $bottom; $localSec; $utcSec; $days : Integer
var $date; $utcDate : Date
var $time : Time
var $utc; $local; $version : Text
var $screens : Collection
var $memory : Object
ARRAY TEXT($names; 0)
ARRAY REAL($values; 0)
ARRAY REAL($counts; 0)

$env:=New object
$env.collectedAt:=ELC_Now

// OS・ハードウェア（マシン名、OSのバージョンと言語、CPU、メモリ、ネットワーク、ボリュームなど）
If (Storage.ELC#Null)
	If (Storage.ELC.system#Null)
		$env.system:=OB Copy(Storage.ELC.system)
	End if
End if
If ($env.system=Null)
	$env.system:=Get system info:C1571
	If (Storage.ELC#Null)
		Use (Storage.ELC)
			Storage.ELC.system:=OB Copy($env.system; ck shared)
		End use
	End if
End if

// 4D アプリケーションの動作状況（CPU使用率、起動からの秒数、PID、ポート、TLS、ネットワーク層など）
$env.application:=Get application info:C1599
$version:=Application version($build; *)
$env.versionLong:=$version
$env.applicationFile:=Application file
$env.active4DFolder:=Get 4D folder(Active 4D Folder)
$env.clientDatabaseFolder:=Get 4D folder(4D Client database folder)

// 言語
$env.localization:=New object
$env.localization.current:=Get database localization(Current localization)
$env.localization.default:=Get database localization(Default localization)
$env.localization.userSystem:=Get database localization(User system localization)
$env.localization.internal4D:=Get database localization(Internal 4D localization)

// タイムゾーン（UTC との差を分で）
$date:=Current date
$time:=Current time
$utc:=String($date; ISO date GMT; $time)  // yyyy-MM-ddTHH:mm:ssZ
$local:=Time string($time)
$utcDate:=Add to date(!00-00-00!; Num(Substring($utc; 1; 4)); Num(Substring($utc; 6; 2)); Num(Substring($utc; 9; 2)))
$days:=$date-$utcDate
$localSec:=(Num(Substring($local; 1; 2))*3600)+(Num(Substring($local; 4; 2))*60)+Num(Substring($local; 7; 2))
$utcSec:=(Num(Substring($utc; 12; 2))*3600)+(Num(Substring($utc; 15; 2))*60)+Num(Substring($utc; 18; 2))
$env.timeZone:=New object
$env.timeZone.offsetMinutes:=(($days*86400)+$localSec-$utcSec)/60
$env.timeZone.utcTime:=Replace string(Substring($utc; 1; 10); "-"; "/")+" "+Substring($utc; 12; 8)

// 画面
$screens:=New collection
$count:=Count screens
For ($i; 1; $count)
	SCREEN COORDINATES($left; $top; $right; $bottom; $i)
	$screens.push(New object("left"; $left; "top"; $top; "right"; $right; "bottom"; $bottom; "width"; $right-$left; "height"; $bottom-$top))
End for
$env.screens:=$screens
$env.menuBarScreen:=Menu bar screen

// 4D のメモリ（キャッシュ、ヒープなど）
GET MEMORY STATISTICS(1; $names; $values; $counts)
$memory:=New object
For ($i; 1; Size of array($names))
	$memory[$names{$i}]:=$values{$i}
End for
$env.memory:=$memory

// プロセス数
$env.processes:=New object("tasks"; Count tasks; "userProcesses"; Count user processes)
