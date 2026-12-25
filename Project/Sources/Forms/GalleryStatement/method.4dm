// GalleryStatement form method. Selecting an artist narrows the sales list;
// the totals always cover every sale in the ledger.

var $event : Object:=FORM Event

Case of
	: ($event.code=On Load)
		Gallery_S_Load

	: ($event.code=On Selection Change)
		If (Form.selected#Null)
			Form.sales:=Form.data.details[String(Form.selected.ID)]
			If (Form.sales=Null)
				Form.sales:=New collection()
			End if
		End if

	: ($event.code=On Clicked)
		Case of
			: (String($event.objectName)="btnRefresh")
				Gallery_S_Load
			: (String($event.objectName)="btnClose")
				CANCEL
		End case
End case
