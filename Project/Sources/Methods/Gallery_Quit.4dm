//%attributes = {"invisible":true}
// Confirms and quits the application from the main form.
If (CONFIRM("Close Atelier Seven?"; "Yes"; "No")=1)
	QUIT 4D
End if
