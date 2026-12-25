//%attributes = {"invisible":true}
#DECLARE($artworkID : Integer) -> $detail : Object
// Builds the detail panel object for one work, including exact money text.
$detail:=New object("ID"; 0; "title"; ""; "artist"; ""; "artistLine"; ""; "medium"; ""; "dimensions"; ""; "priceText"; ""; "commissionText"; ""; "statusLabel"; ""; "statusLine"; ""; "provenance"; ""; "placementText"; ""; "saleText"; ""; "canPlace"; False; "canSell"; False; "thumb"; Null)

var $artwork : cs.ArtworksEntity:=ds.Artworks.get($artworkID)
If ($artwork=Null)
	return $detail
End if

var $artistName : Text:="Unknown artist"
var $artist : cs.ArtistsEntity:=$artwork.artist
If ($artist#Null)
	$artistName:=$artist.name
End if

var $sale : cs.SalesEntity:=$artwork.sales.first()
var $placements : cs.PlacementsSelection:=$artwork.placements

var $statusLabel : Text:="AVAILABLE"
var $statusLine : Text:="Available for sale on the gallery floor."
var $canSell : Boolean:=True
If ($sale#Null)
	$statusLabel:="SOLD"
	$statusLine:="Sold "+Gallery_DateText($sale.saleDate)+" to "+$sale.buyerName+"."
	$canSell:=False
Else
	If ($placements.length>0)
		$statusLabel:="ON WALL"
		$statusLine:="Hanging now - available for sale."
	End if
End if

var $saleText : Text:="No sale recorded."
If ($sale#Null)
	$saleText:="Sold "+Gallery_DateText($sale.saleDate)+" to "+$sale.buyerName+" for "+Gallery_CentsText($sale.grossCents)+"."+Char(13)+"Gallery commission "+Gallery_CentsText($sale.commissionCents)+" ("+Gallery_BpsText($sale.commissionBps)+"); artist proceeds "+Gallery_CentsText($sale.proceedsCents)+"."
End if

var $placementText : Text:="Not placed in an exhibition yet."
If ($placements.length>0)
	$placementText:=""
	var $placement : cs.PlacementsEntity
	For each ($placement; $placements)
		var $exhibition : cs.ExhibitionsEntity:=$placement.exhibition
		var $title : Text:="Unknown exhibition"
		If ($exhibition#Null)
			$title:=$exhibition.title
		End if
		If (Length($placementText)>0)
			$placementText:=$placementText+Char(13)
		End if
		$placementText:=$placementText+$title+" - "+$placement.wallLabel+" - placed "+Gallery_DateText($placement.placedDate)
	End for each
End if

var $pic : Picture
var $imageName : Text:=String($artwork.imageName)
If ($imageName#"")
	var $pictureFile : 4D.File:=File("/RESOURCES/artwork/"+$imageName)
	If ($pictureFile.exists)
		READ PICTURE FILE($pictureFile.platformPath; $pic)
	End if
End if

$detail.ID:=$artwork.ID
$detail.title:=$artwork.title
$detail.artist:=$artistName
$detail.artistLine:=$artistName+" - "+String($artwork.year)
$detail.medium:=$artwork.medium
$detail.dimensions:=$artwork.dimensions
$detail.priceText:="USD "+Gallery_CentsText($artwork.listPriceCents)
$detail.commissionText:=Gallery_BpsText($artwork.commissionBps)
$detail.statusLabel:=$statusLabel
$detail.statusLine:=$statusLine
$detail.provenance:=$artwork.provenance
$detail.placementText:=$placementText
$detail.saleText:=$saleText
$detail.canPlace:=$canSell
$detail.canSell:=$canSell
$detail.thumb:=$pic
return $detail
