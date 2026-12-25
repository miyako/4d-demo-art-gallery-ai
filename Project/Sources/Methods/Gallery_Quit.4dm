//%attributes = {"invisible":true}
// Confirms and quits the application from the main form.
CONFIRM("Close Atelier Seven?"; "Close"; "Stay")
If (OK=1)
	QUIT 4D
End if
