//%attributes = {"invisible":true}
// 現在のローカル日時を "yyyy/MM/dd HH:mm:ss" で返す。
// JSON Parse が日付型に変換しないよう、ISO 形式は使わない。
#DECLARE() -> $now : Text

var $date : Date
var $time : Time

$date:=Current date
$time:=Current time
$now:=String(Year of($date); "0000")+"/"+String(Month of($date); "00")+"/"+String(Day of($date); "00")+" "+Time string($time)
