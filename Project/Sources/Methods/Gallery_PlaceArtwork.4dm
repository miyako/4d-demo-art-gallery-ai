//%attributes = {"invisible":true}
#DECLARE($artworkID : Integer; $exhibitionID : Integer; $wallLabel : Text) -> $result : Object
// Places a work on an exhibition wall. A sold work cannot be placed, and the
// same work cannot be placed twice in the same exhibition.
$result:=New object("success"; False; "message"; "")

var $artwork : cs.ArtworksEntity:=ds.Artworks.get($artworkID)
If ($artwork=Null)
	$result.message:="That artwork no longer exists."
	return $result
End if

var $exhibition : cs.ExhibitionsEntity:=ds.Exhibitions.get($exhibitionID)
If ($exhibition=Null)
	$result.message:="Choose an exhibition first."
	return $result
End if

var $sales : cs.SalesSelection:=ds.Sales.query("artworkID = :1"; $artworkID)
If ($sales.length>0)
	$result.message:="Placement rejected: "+$artwork.title+" is sold and cannot hang in an exhibition."
	return $result
End if

var $existing : cs.PlacementsSelection:=ds.Placements.query("artworkID = :1 and exhibitionID = :2"; $artworkID; $exhibitionID)
If ($existing.length>0)
	$result.message:=$artwork.title+" is already on the wall of "+$exhibition.title+"."
	return $result
End if

var $label : Text:=$wallLabel
$label:=Replace string($label; Char(13); " ")
$label:=Trim($label)
If ($label="")
	$label:="Wall unassigned"
End if
If (Length($label)>60)
	$label:=Substring($label; 1; 60)
End if

var $placement : cs.PlacementsEntity:=ds.Placements.new()
$placement.artwork:=$artwork
$placement.exhibition:=$exhibition
$placement.wallLabel:=$label
$placement.placedDate:=Current date
var $s : Object:=$placement.save()
If (Not($s.success))
	$result.message:="Could not save the placement: "+String($s.statusText)
	return $result
End if

$result.success:=True
$result.message:=$artwork.title+" placed in "+$exhibition.title+" ("+$label+")."
return $result
