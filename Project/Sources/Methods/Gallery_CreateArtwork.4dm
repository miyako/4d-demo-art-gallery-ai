//%attributes = {"invisible":true}
#DECLARE($title : Text; $artistID : Integer; $year : Integer; $medium : Text; $dimensions : Text; $listPriceCents : Integer; $commissionBps : Integer; $provenance : Text) -> $result : Object
// Creates one new consignment. This is the single authority for artwork
// intake: the same validations apply whether the modal form or a test calls it.
// A new work starts available, is not placed or sold, and receives the neutral
// placeholder image until a real photograph is added by a curator.
$result:=New object("success"; False; "message"; ""; "artworkID"; 0)

$title:=Trim(Replace string($title; Char(13); " "))
$medium:=Trim(Replace string($medium; Char(13); " "))
$dimensions:=Trim(Replace string($dimensions; Char(13); " "))
$provenance:=Trim($provenance)

If ($title="")
	$result.message:="Enter a title for the artwork."
	return $result
End if
If (Length($title)>160)
	$result.message:="The title is limited to 160 characters."
	return $result
End if

var $artist : cs.ArtistsEntity:=ds.Artists.get($artistID)
If ($artist=Null)
	$result.message:="Choose the artist who consigns the work."
	return $result
End if

If (($year<1000) | ($year>(Year of(Current date)+1)))
	$result.message:="Enter a four-digit year, no later than next year."
	return $result
End if
If ($medium="")
	$result.message:="Enter the medium."
	return $result
End if
If (Length($medium)>120)
	$result.message:="The medium is limited to 120 characters."
	return $result
End if
If ($dimensions="")
	$result.message:="Enter the dimensions."
	return $result
End if
If (Length($dimensions)>80)
	$result.message:="The dimensions are limited to 80 characters."
	return $result
End if

If ($listPriceCents<=0)
	$result.message:="Enter a list price greater than zero."
	return $result
End if
If (($commissionBps<0) | ($commissionBps>10000))
	$result.message:="Commission must be between 0 and 100 percent."
	return $result
End if
If ($provenance="")
	$provenance:="New consignment - provenance to be recorded."
End if

var $artwork : cs.ArtworksEntity:=ds.Artworks.new()
$artwork.title:=$title
$artwork.artist:=$artist
$artwork.year:=$year
$artwork.medium:=$medium
$artwork.dimensions:=$dimensions
$artwork.listPriceCents:=$listPriceCents
$artwork.commissionBps:=$commissionBps
$artwork.provenance:=$provenance
$artwork.imageName:="placeholder.svg.png"
$artwork.createdDate:=Current date
var $s : Object:=$artwork.save()
If (Not($s.success))
	$result.message:="Could not save the artwork: "+String($s.statusText)
	return $result
End if

$result.success:=True
$result.artworkID:=$artwork.ID
$result.message:=$title+" added to the wall, available for placement and sale."
return $result
