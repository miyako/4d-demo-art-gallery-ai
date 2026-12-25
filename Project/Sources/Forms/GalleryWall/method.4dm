// GalleryWall form method. Dispatches its events to the wall workflow.
// The form is opened non-blocking from Gallery_Start; the child forms are
// short-lived modals opened from the branches below.

var $event : Object:=FORM Event
var $win : Integer

Case of
	: ($event.code=On Load)
		Gallery_W_Reload(0; "Ready. Pick a work on the wall, then place it in an exhibition or record its sale.")

	: ($event.code=On Selection Change)
		If (Form.selected#Null)
			Form.detail:=Gallery_Detail(Num(Form.selected.ID))
			Form.stats:=Gallery_Stats()
			OBJECT SET ENABLED(*; "btnPlace"; Form.detail.canPlace)
			OBJECT SET ENABLED(*; "btnSell"; Form.detail.canSell)
		End if

	: ($event.code=On Clicked)
		var $object : Text:=String($event.objectName)
		Case of
			: ($object="btnIntake")
				var $intake : Object:=New object("success"; False; "message"; ""; "artworkID"; 0)
				$win:=Open form window("GalleryIntake"; Movable dialog box)
				SET WINDOW RECT(340; 180; 1100; 820)
				DIALOG("GalleryIntake"; $intake)
				CLOSE WINDOW
				If (Bool($intake.success))
					Gallery_W_Reload(Num($intake.artworkID); String($intake.message))
				End if

			: ($object="btnPlace")
				If ((Form.detail#Null) & (Form.detail.canPlace))
					var $artworkID : Integer:=Num(Form.detail.ID)
					var $place : Object:=New object("artworkID"; $artworkID; "artworkTitle"; Form.detail.title; "success"; False; "message"; "")
					$win:=Open form window("GalleryPlace"; Movable dialog box)
					SET WINDOW RECT(360; 200; 1060; 780)
					DIALOG("GalleryPlace"; $place)
					CLOSE WINDOW
					If (Bool($place.success))
						Gallery_W_Reload($artworkID; String($place.message))
					End if
				End if

			: ($object="btnSell")
				If ((Form.detail#Null) & (Form.detail.canSell))
					var $saleArtworkID : Integer:=Num(Form.detail.ID)
					var $sale : Object:=New object("artworkID"; $saleArtworkID; "artworkTitle"; Form.detail.title; "listPriceCents"; Num(Form.detail.priceCents); "commissionBps"; Num(Form.detail.commissionBps); "success"; False; "message"; "")
					$win:=Open form window("GallerySale"; Movable dialog box)
					SET WINDOW RECT(360; 180; 1060; 820)
					DIALOG("GallerySale"; $sale)
					CLOSE WINDOW
					If (Bool($sale.success))
						Gallery_W_Reload($saleArtworkID; String($sale.message))
					End if
				End if

			: ($object="btnStatement")
				$win:=Open form window("GalleryStatement"; Movable dialog box)
				SET WINDOW RECT(200; 130; 1200; 790)
				DIALOG("GalleryStatement"; New object)
				CLOSE WINDOW

			: ($object="btnTutorial")
				$win:=Open form window("GalleryTutorial"; Movable dialog box)
				SET WINDOW RECT(340; 200; 1100; 780)
				DIALOG("GalleryTutorial"; New object)
				CLOSE WINDOW

			: ($object="btnQuit")
				Gallery_Quit
		End case
End case
