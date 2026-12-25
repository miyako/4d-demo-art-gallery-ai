//%attributes = {"invisible":true}
#DECLARE($artworkID : Integer; $message : Text)
// Runs in the GalleryWall form. Rebuilds the rows, counters and detail from the
// ledger, then restores the selection by artwork ID so dialogs refresh in place.
Form.rows:=Gallery_WallRows()
Form.stats:=Gallery_Stats()
Form.emptyMessage:=""
Form.selected:=Null
Form.detail:=Gallery_Detail(0)

var $pos : Integer:=-1
var $i : Integer:=0
While ($i<Form.rows.length)
	If ($pos<0)
		If ($artworkID=0)
			$pos:=$i
		Else
			If (Num(Form.rows[$i].ID)=$artworkID)
				$pos:=$i
			End if
		End if
	End if
	$i:=$i+1
End while
If (($pos<0) & (Form.rows.length>0))
	$pos:=0
End if

If ($pos>=0)
	Form.selected:=Form.rows[$pos]
	Form.detail:=Gallery_Detail(Num(Form.selected.ID))
	Try
		LISTBOX SELECT ROW(*; "lbWall"; $pos+1; lk replace selection)
	Catch
		// Selection is cosmetic; the detail panel is already filled.
	End try
Else
	Form.emptyMessage:="No artworks in the ledger yet."
End if

OBJECT SET ENABLED(*; "btnPlace"; Form.detail.canPlace)
OBJECT SET ENABLED(*; "btnSell"; Form.detail.canSell)
Form.statusMessage:=$message
