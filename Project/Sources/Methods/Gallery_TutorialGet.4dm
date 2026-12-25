//%attributes = {"invisible":true}
// Reads the tutorial position from a small file in the data folder.
#DECLARE() -> $out : Object
var $state : Object:=New object("step"; 0; "done"; False)
var $file : 4D.File:=File("/DATA/tutorial.json")
If ($file.exists)
	Try
		var $parsed : Object:=JSON Parse($file.getText())
		$state.step:=Num(String($parsed.step))
		$state.done:=Bool($parsed.done)
	Catch
		// An unreadable progress file simply restarts the tutorial.
	End try
End if
var $steps : Collection:=Gallery_TutorialSteps()
If ($state.step<0)
	$state.step:=0
End if
If ($state.step>($steps.length-1))
	$state.step:=$steps.length-1
End if
return $state
