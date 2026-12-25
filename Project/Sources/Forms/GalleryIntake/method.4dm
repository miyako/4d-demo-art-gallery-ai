// GalleryIntake form method. Entry errors stay in Form.message and the modal
// stays open; a successful save accepts and GalleryWall reloads with the new
// work selected. No partial records are left by a failed validation.

var $event : Object:=FORM Event

Case of
	: ($event.code=On Load)
		Form.success:=False
		Form.message:="Enter the work's details, choose its artist, then press Add artwork."
		Form.title:=""
		Form.year:=String(Year of(Current date))
		Form.medium:=""
		Form.dimensions:=""
		Form.priceText:=""
		Form.commissionText:="30"
		Form.provenance:=""
		Form.artists:=Gallery_ArtistRows()
		Form.selected:=Null

	: ($event.code=On Selection Change)
		If (Form.selected#Null)
			Form.message:="Artist selected: "+Form.selected.name+"."
		End if

	: ($event.code=On Clicked)
		If (String($event.objectName)="btnAdd")
			var $artistID : Integer:=0
			If (Form.selected#Null)
				$artistID:=Num(Form.selected.ID)
			End if
			var $priceCents : Integer:=Gallery_MoneyToCents(String(Form.priceText))
			var $commissionBps : Integer:=Gallery_MoneyToCents(String(Form.commissionText))
			var $result : Object:=Gallery_CreateArtwork(String(Form.title); $artistID; Num(String(Form.year)); String(Form.medium); String(Form.dimensions); $priceCents; $commissionBps; String(Form.provenance))
			If (Bool($result.success))
				Form.success:=True
				Form.message:=String($result.message)
				ACCEPT
			Else
				Form.message:=String($result.message)
			End if
		End if
End case
