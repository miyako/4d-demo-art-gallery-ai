//%attributes = {"invisible":true}
// Runs in the GallerySale form on load and on every data change.
var $preview : Object:=Gallery_SalePreview(String(Form.grossText); String(Form.commissionText))
Form.previewCommission:=$preview.commissionText
Form.previewProceeds:=$preview.proceedsText
Form.previewNote:=$preview.note
