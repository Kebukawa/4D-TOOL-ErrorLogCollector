//%attributes = {"invisible":true,"lang":"en"}
// 現在のローカル日時を "yyyy/MM/dd HH:mm:ss" で返す。
// JSON Parse が日付型に変換しないよう、ISO 形式は使わない。
#DECLARE()->$now : Text

var $date : Date
var $time : Time

$date:=Current date:C33
$time:=Current time:C178
$now:=String:C10(Year of:C25($date); "0000")+"/"+String:C10(Month of:C24($date); "00")+"/"+String:C10(Day of:C23($date); "00")+" "+Time string:C180($time)
