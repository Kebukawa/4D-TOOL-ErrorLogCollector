//%attributes = {"invisible":true,"lang":"en"}
// 設定の文字（error / warn / info / debug / trace）で診断ログのレベルを設定する
#DECLARE($level : Text)

Case of 
	: ($level="error")
		SET DATABASE PARAMETER:C642(Diagnostic log level:K37:108; Log error:K37:113)
	: ($level="warn")
		SET DATABASE PARAMETER:C642(Diagnostic log level:K37:108; Log warn:K37:112)
	: ($level="debug")
		SET DATABASE PARAMETER:C642(Diagnostic log level:K37:108; Log debug:K37:110)
	: ($level="trace")
		SET DATABASE PARAMETER:C642(Diagnostic log level:K37:108; Log trace:K37:109)
	Else 
		SET DATABASE PARAMETER:C642(Diagnostic log level:K37:108; Log info:K37:111)
End case 
