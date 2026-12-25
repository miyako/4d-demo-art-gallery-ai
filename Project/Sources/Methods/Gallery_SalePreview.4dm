//%attributes = {"invisible":true}
#DECLARE($grossText : Text; $commissionText : Text) -> $preview : Object
// Live split preview for the sale dialog. Uses the same integer arithmetic as
// Gallery_RecordSale, so what the operator sees is what gets stored.
$preview:=New object("valid"; False; "commissionText"; "-"; "proceedsText"; "-"; "note"; "Enter a sale amount greater than zero to see the split.")

var $gross : Integer:=Gallery_MoneyToCents($grossText)
If ($gross<=0)
	$preview.note:="Enter a sale amount greater than zero."
	return $preview
End if

var $bps : Integer:=Gallery_MoneyToCents($commissionText)
If (($bps<0) | ($bps>10000))
	$preview.note:="Commission must be between 0 and 100 percent."
	return $preview
End if

var $commission : Integer:=($gross*$bps+5000)\10000
var $proceeds : Integer:=$gross-$commission
$preview.valid:=True
$preview.commissionText:=Gallery_CentsText($commission)
$preview.proceedsText:=Gallery_CentsText($proceeds)
$preview.note:=Gallery_BpsText($bps)+" gallery commission on "+Gallery_CentsText($gross)+", plus "+Gallery_CentsText($proceeds)+" to the artist."
return $preview
