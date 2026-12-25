//%attributes = {"invisible":true}
#DECLARE($artworkID : Integer; $grossCents : Integer; $commissionBps : Integer; $buyerName : Text) -> $result : Object
// The single authority for recording a sale. Rejects a second sale of the same
// work, validates the money and computes exact integer commission and proceeds.
$result:=New object("success"; False; "message"; ""; "saleID"; 0; "commissionCents"; 0; "proceedsCents"; 0)

var $artwork : cs.ArtworksEntity:=ds.Artworks.get($artworkID)
If ($artwork=Null)
	$result.message:="That artwork no longer exists."
	return $result
End if

var $existing : cs.SalesSelection:=ds.Sales.query("artworkID = :1"; $artworkID)
If ($existing.length>0)
	$result.message:="Sale rejected: "+$artwork.title+" was already sold on "+Gallery_DateText($existing.first().saleDate)+"."
	return $result
End if

If ($grossCents<=0)
	$result.message:="Enter a sale amount greater than zero."
	return $result
End if
If (($commissionBps<0) | ($commissionBps>10000))
	$result.message:="Commission must be between 0 and 100 percent."
	return $result
End if

var $buyer : Text:=Replace string($buyerName; Char(13); " ")
$buyer:=Trim($buyer)
If ($buyer="")
	$result.message:="Enter the buyer name or collection."
	return $result
End if
If (Length($buyer)>120)
	$buyer:=Substring($buyer; 1; 120)
End if

// Exact integer money: commission rounds half up to the nearest cent.
var $commission : Integer:=($grossCents*$commissionBps+5000)\10000
var $proceeds : Integer:=$grossCents-$commission

var $sale : cs.SalesEntity:=ds.Sales.new()
$sale.artwork:=$artwork
$sale.buyerName:=$buyer
$sale.saleDate:=Current date
$sale.grossCents:=$grossCents
$sale.commissionBps:=$commissionBps
$sale.commissionCents:=$commission
$sale.proceedsCents:=$proceeds
var $s : Object:=$sale.save()
If (Not($s.success))
	$result.message:="Could not record the sale: "+String($s.statusText)
	return $result
End if

$result.success:=True
$result.saleID:=$sale.ID
$result.commissionCents:=$commission
$result.proceedsCents:=$proceeds
$result.message:=$artwork.title+" sold for "+Gallery_CentsText($grossCents)+". Gallery commission "+Gallery_CentsText($commission)+"; artist proceeds "+Gallery_CentsText($proceeds)+"."
return $result
