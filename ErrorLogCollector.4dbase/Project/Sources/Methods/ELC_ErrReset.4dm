//%attributes = {"invisible":true,"lang":"en"}
// コンポーネント内のエラー状態をリセットし、このプロセスにコンポーネント用のエラー処理を設定する。
// コンポーネントの処理の入口（ワーカー、サーバー側メソッド、管理画面）で最初に呼ぶ。

var ELC_errFlag : Boolean
var ELC_lastErr : Object
var ELC_errList : Collection
var ELC_inErrLog : Boolean

ELC_errFlag:=False:C215
ELC_lastErr:=Null:C1517
ELC_errList:=New collection:C1472
ELC_inErrLog:=False:C215
ON ERR CALL:C155("ELC_ComponentErr"; ek local:K92:1)
