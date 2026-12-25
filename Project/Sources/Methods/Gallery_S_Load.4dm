//%attributes = {"invisible":true}
// Loads the commission statement into the GalleryStatement form. Everything is
// recomputed from Sales, so reopening the form or the application is identical.
Form.data:=Gallery_StatementData()
Form.rows:=Form.data.artists
Form.totalWorks:=Form.data.totalWorksText
Form.totalGross:=Form.data.totalGrossText
Form.totalCommission:=Form.data.totalCommissionText
Form.totalProceeds:=Form.data.totalProceedsText
Form.asOf:="As of "+Gallery_DateText(Current date)
Form.selected:=Null
Form.sales:=New collection()
If (Form.rows.length>0)
	Form.selected:=Form.rows[1]
	Form.sales:=Form.data.details[String(Form.selected.ID)]
	Try
		LISTBOX SELECT ROW(*; "lbArtists"; 1; lk replace selection)
	Catch
		// Selection is cosmetic; the sales list is already filled.
	End try
End if
If (Form.sales=Null)
	Form.sales:=New collection()
End if
Form.note:=String(Form.rows.length)+" artist(s) with recorded sales. Totals are recomputed from the sales ledger."
