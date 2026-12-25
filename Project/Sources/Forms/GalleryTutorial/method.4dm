// GalleryTutorial form method. Progress lives in /DATA/tutorial.json through
// Gallery_TutorialGet / Gallery_TutorialSet - never in a business table.

var $event : Object:=FORM Event

Case of
	: ($event.code=On Load)
		Form.steps:=Gallery_TutorialSteps()
		var $state : Object:=Gallery_TutorialGet()
		Form.stepIndex:=Num($state.step)
		Form.tip:=""
		Gallery_T_Show

	: ($event.code=On Clicked)
		Case of
			: (String($event.objectName)="btnReplay")
				Form.stepIndex:=0
				Gallery_TutorialSet(0; False)
				Gallery_T_Show

			: (String($event.objectName)="btnBack")
				If (Form.stepIndex>0)
					Form.stepIndex:=Form.stepIndex-1
					Gallery_TutorialSet(Form.stepIndex; False)
					Gallery_T_Show
				End if

			: (String($event.objectName)="btnNext")
				If (Form.stepIndex>=(Form.steps.length-1))
					Gallery_TutorialSet(Form.stepIndex; True)
					ACCEPT
				Else
					Form.stepIndex:=Form.stepIndex+1
					Gallery_TutorialSet(Form.stepIndex; False)
					Gallery_T_Show
				End if

			: (String($event.objectName)="btnSkip")
				Gallery_TutorialSet(Form.stepIndex; True)
				ACCEPT
		End case
End case
