//%attributes = {"invisible":true,"lang":"en"}
// このクライアントの環境（OS・ハードウェア、4Dの動作状況、言語、画面、タイムゾーン、メモリ、プロセス数）を返す。
// OS・ハードウェアの情報（Get system info）は取得に時間がかかることがあるので、最初に一度だけ取得して
// Storage.ELC.system に保存し、以後はそれを使う（ELC_Client_Startup のセッション登録時に取得される）。
// それ以外の情報は、呼ばれるたびにその時点の値を取得する。
// 日時は JSON Parse が日付型に変換しないよう、ISO 形式ではなく "yyyy/MM/dd HH:mm:ss" で書く。
#DECLARE()->$env : Object

var $build; $count; $i; $left; $top; $right; $bottom; $localSec; $utcSec; $days : Integer
var $date; $utcDate : Date
var $time : Time
var $utc; $local; $version : Text
var $screens : Collection
var $memory : Object
ARRAY TEXT:C222($names; 0)
ARRAY REAL:C219($values; 0)
ARRAY REAL:C219($counts; 0)

$env:=New object:C1471
$env.collectedAt:=ELC_Now

// OS・ハードウェア（マシン名、OSのバージョンと言語、CPU、メモリ、ネットワーク、ボリュームなど）
If (Storage:C1525.ELC#Null:C1517)
	If (Storage:C1525.ELC.system#Null:C1517)
		$env.system:=OB Copy:C1225(Storage:C1525.ELC.system)
	End if 
End if 
If ($env.system=Null:C1517)
	$env.system:=Get system info:C1571
	If (Storage:C1525.ELC#Null:C1517)
		Use (Storage:C1525.ELC)
			// 入れ子のオブジェクト・コレクションを含むので、ck shared だけでコピーすると別の共有グループになり、
			// Storage.ELC に代入できない（-10724）。groupWith に Storage.ELC を渡して同じグループにする
			Storage:C1525.ELC.system:=OB Copy:C1225($env.system; ck shared:K85:29; Storage:C1525.ELC)
		End use 
	End if 
End if 

// 4D アプリケーションの動作状況（CPU使用率、起動からの秒数、PID、ポート、TLS、ネットワーク層など）
$env.application:=Get application info:C1599
$version:=Application version:C493($build; *)
$env.versionLong:=$version
$env.applicationFile:=Application file:C491
$env.active4DFolder:=Get 4D folder:C485(Active 4D Folder:K5:10)
$env.clientDatabaseFolder:=Get 4D folder:C485(4D Client database folder:K5:13)

// 言語
$env.localization:=New object:C1471
$env.localization.current:=Get database localization:C1009(Current localization:K5:22)
$env.localization.default:=Get database localization:C1009(Default localization:K5:21)
$env.localization.userSystem:=Get database localization:C1009(User system localization:K5:23)
$env.localization.internal4D:=Get database localization:C1009(Internal 4D localization:K5:24)

// タイムゾーン（UTC との差を分で）
$date:=Current date:C33
$time:=Current time:C178
$utc:=String:C10($date; ISO date GMT:K1:10; $time)  // yyyy-MM-ddTHH:mm:ssZ
$local:=Time string:C180($time)
$utcDate:=Add to date:C393(!00-00-00!; Num:C11(Substring:C12($utc; 1; 4)); Num:C11(Substring:C12($utc; 6; 2)); Num:C11(Substring:C12($utc; 9; 2)))
$days:=$date-$utcDate
$localSec:=(Num:C11(Substring:C12($local; 1; 2))*3600)+(Num:C11(Substring:C12($local; 4; 2))*60)+Num:C11(Substring:C12($local; 7; 2))
$utcSec:=(Num:C11(Substring:C12($utc; 12; 2))*3600)+(Num:C11(Substring:C12($utc; 15; 2))*60)+Num:C11(Substring:C12($utc; 18; 2))
$env.timeZone:=New object:C1471
$env.timeZone.offsetMinutes:=(($days*86400)+$localSec-$utcSec)/60
$env.timeZone.utcTime:=Replace string:C233(Substring:C12($utc; 1; 10); "-"; "/")+" "+Substring:C12($utc; 12; 8)

// 画面
$screens:=New collection:C1472
$count:=Count screens:C437
For ($i; 1; $count)
	SCREEN COORDINATES:C438($left; $top; $right; $bottom; $i)
	$screens.push(New object:C1471("left"; $left; "top"; $top; "right"; $right; "bottom"; $bottom; "width"; $right-$left; "height"; $bottom-$top))
End for 
$env.screens:=$screens
$env.menuBarScreen:=Menu bar screen:C441

// 4D のメモリ（キャッシュ、ヒープなど）
GET MEMORY STATISTICS:C1118(1; $names; $values; $counts)
$memory:=New object:C1471
For ($i; 1; Size of array:C274($names))
	$memory[$names{$i}]:=$values{$i}
End for 
$env.memory:=$memory

// プロセス数
$env.processes:=New object:C1471("tasks"; Count tasks:C335; "userProcesses"; Count user processes:C343)
