// GallerySale form method. The live preview and the stored split use the same
// integer-cent helpers, so the numbers shown before the click are the numbers saved.

var $event : Object:=FORM Event

Case of
	: ($event.code=On Load)
		Form.success:=False
		Form.buyerName:=""
		Form.message:=""
		Form.grossText:=Gallery_MoneyInputText(Num(Form.listPriceCents))
		Form.commissionText:=String(Num(Form.commissionBps)/100)
		Form.previewCommission:="-"
		Form.previewProceeds:="-"
		Form.previewNote:=""
		Gallery_SaleUpdatePreview

	: ($event.code=On Data Change)
		Gallery_SaleUpdatePreview

	: ($event.code=On Clicked)
		If (String($event.objectName)="btnRecord")
			var $gross : Integer:=Gallery_MoneyToCents(String(Form.grossText))
			var $bps : Integer:=Gallery_MoneyToCents(String(Form.commissionText))
			var $result : Object:=Gallery_RecordSale(Num(Form.artworkID); $gross; $bps; String(Form.buyerName))
			Form.message:=$result.message
			If ($result.success)
				Form.success:=True
				ACCEPT
			End if
		End if
End case
