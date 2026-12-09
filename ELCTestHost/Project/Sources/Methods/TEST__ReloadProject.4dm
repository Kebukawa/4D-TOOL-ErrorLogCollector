//%attributes = {"executedOnServer":true}


If (Current process name=Current method name)
	RELOAD PROJECT
Else 
	Execute on server(Current method name; 0; Current method name)
End if 

