//%attributes = {"invisible":true}
// Renders the current tutorial step into the GalleryTutorial form.
var $steps : Collection:=Form.steps
If (Form.stepIndex<0)
	Form.stepIndex:=0
End if
If (Form.stepIndex>($steps.length-1))
	Form.stepIndex:=$steps.length-1
End if
var $step : Object:=$steps[Form.stepIndex]
Form.stepTitle:=String($step.title)
Form.stepBody:=String($step.body)
Form.progress:="Step "+String(Form.stepIndex+1)+" of "+String($steps.length)
If (Form.stepIndex=($steps.length-1))
	OBJECT SET TITLE(*; "btnNext"; "Finish")
	Form.tip:="Press Finish to close the tour. The Tutorial button reopens it, and Replay starts from step 1."
Else
	OBJECT SET TITLE(*; "btnNext"; "Next")
	Form.tip:="Your place is saved. Close the tour at any time and press Tutorial to resume."
End if
