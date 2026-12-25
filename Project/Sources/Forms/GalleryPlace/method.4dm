// GalleryPlace form method. Form (the DIALOG data object) carries artworkID,
// artworkTitle, selected and message back to GalleryWall.

var $event : Object:=FORM Event

Case of
	: ($event.code=On Load)
		Form.exhibitions:=Gallery_ExhibitionRows()
		Form.selected:=Null
		Form.wallLabel:=""
		Form.success:=False
		If (Form.artworkTitle=Null)
			Form.artworkTitle:=""
		End if
		Form.message:="Choose the room, then name the wall position."

	: ($event.code=On Selection Change)
		If (Form.selected#Null)
			Form.message:="Selected: "+Form.selected.title+"."
		End if

	: ($event.code=On Clicked)
		If (String($event.objectName)="btnPlaceWork")
			If (Form.selected=Null)
				Form.message:="Choose an exhibition first."
			Else
				var $result : Object:=Gallery_PlaceArtwork(Num(Form.artworkID); Num(Form.selected.ID); String(Form.wallLabel))
				Form.message:=$result.message
				If ($result.success)
					Form.success:=True
					ACCEPT
				End if
			End if
		End if
End case
