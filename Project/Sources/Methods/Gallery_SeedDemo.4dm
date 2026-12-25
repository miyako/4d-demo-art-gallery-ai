//%attributes = {"invisible":true}
// Inserts the sample gallery inside one transaction. Returns {success; message}.
// All money is stored as integer cents; commission as integer basis points.

#DECLARE() -> $out : Object
var $result : Object:=New object("success"; False; "message"; "")
START TRANSACTION
var $today : Date:=Current date

// ---- Artists -------------------------------------------------------------
var $mira : cs.ArtistsEntity:=ds.Artists.new()
$mira.name:="Mira Okonkwo"
$mira.country:="United Kingdom"
$mira.bio:="Mira Okonkwo paints tidal light and the slow geometry of shorelines. Born in Lagos, based in Margate."
var $s : Object:=$mira.save()
If (Not($s.success))
	CANCEL TRANSACTION
	$result.message:="artist 1: "+String($s.statusText)
	return $result
End if

var $leonor : cs.ArtistsEntity:=ds.Artists.new()
$leonor.name:="Leonor Vieira"
$leonor.country:="Brazil"
$leonor.bio:="Leonor Vieira works between painting and textile, growing garden forms out of thread and pigment."
$s:=$leonor.save()
If (Not($s.success))
	CANCEL TRANSACTION
	$result.message:="artist 2: "+String($s.statusText)
	return $result
End if

var $tomas : cs.ArtistsEntity:=ds.Artists.new()
$tomas.name:="Tomas Beck"
$tomas.country:="Iceland"
$tomas.bio:="Tomas Beck records ice, weather and the northern sky in prints and panels."
$s:=$tomas.save()
If (Not($s.success))
	CANCEL TRANSACTION
	$result.message:="artist 3: "+String($s.statusText)
	return $result
End if

// ---- Exhibitions ---------------------------------------------------------
var $winter : cs.ExhibitionsEntity:=ds.Exhibitions.new()
$winter.title:="Winter Light"
$winter.venue:="North Room"
$winter.startDate:=$today-7
$winter.endDate:=$today+50
$winter.note:="A winter group show on slow light, tides and cold landscapes."
$s:=$winter.save()
If (Not($s.success))
	CANCEL TRANSACTION
	$result.message:="exhibition 1: "+String($s.statusText)
	return $result
End if

var $salt : cs.ExhibitionsEntity:=ds.Exhibitions.new()
$salt.title:="Salt & Silver"
$salt.venue:="Dockside Room"
$salt.startDate:=$today-400
$salt.endDate:=$today-350
$salt.note:="Closed exhibition. Kept for provenance history."
$s:=$salt.save()
If (Not($s.success))
	CANCEL TRANSACTION
	$result.message:="exhibition 2: "+String($s.statusText)
	return $result
End if

// ---- Artworks ------------------------------------------------------------
var $artwork : cs.ArtworksEntity
var $soldArtwork : cs.ArtworksEntity

// 1. Tidal Memory — already sold, so the statement has history on first open.
$artwork:=ds.Artworks.new()
$artwork.title:="Tidal Memory"
$artwork.artist:=$mira
$artwork.year:=2024
$artwork.medium:="Oil and raw pigment on linen"
$artwork.dimensions:="120 x 90 cm"
$artwork.listPriceCents:=240000
$artwork.commissionBps:=3000
$artwork.provenance:="Consigned directly by the artist in March 2025; exhibited in Salt & Silver."
$artwork.imageName:="tidal.svg.png"
$artwork.createdDate:=$today-40
$s:=$artwork.save()
If (Not($s.success))
	CANCEL TRANSACTION
	$result.message:="artwork 1: "+String($s.statusText)
	return $result
End if
$soldArtwork:=$artwork

// 2. Low Tide, Station IV — the USD 1,000 acceptance work.
$artwork:=ds.Artworks.new()
$artwork.title:="Low Tide, Station IV"
$artwork.artist:=$mira
$artwork.year:=2025
$artwork.medium:="Oil on linen"
$artwork.dimensions:="60 x 80 cm"
$artwork.listPriceCents:=100000
$artwork.commissionBps:=3000
$artwork.provenance:="Consigned directly by the artist, November 2026; studio fresh."
$artwork.imageName:="lowtide.svg.png"
$artwork.createdDate:=$today-20
$s:=$artwork.save()
If (Not($s.success))
	CANCEL TRANSACTION
	$result.message:="artwork 2: "+String($s.statusText)
	return $result
End if

// 3. The Garden Remembers — already on the wall of Winter Light.
var $garden : cs.ArtworksEntity:=ds.Artworks.new()
$garden.title:="The Garden Remembers"
$garden.artist:=$leonor
$garden.year:=2024
$garden.medium:="Acrylic and thread on canvas"
$garden.dimensions:="90 x 90 cm"
$garden.listPriceCents:=160000
$garden.commissionBps:=2500
$garden.provenance:="Consigned by the artist via Galeria Norte, Sao Paulo; first shown at Winter Light."
$garden.imageName:="garden.svg.png"
$garden.createdDate:=$today-60
$s:=$garden.save()
If (Not($s.success))
	CANCEL TRANSACTION
	$result.message:="artwork 3: "+String($s.statusText)
	return $result
End if

// 4. Night Orchard
$artwork:=ds.Artworks.new()
$artwork.title:="Night Orchard"
$artwork.artist:=$leonor
$artwork.year:=2025
$artwork.medium:="Monotype and watercolour"
$artwork.dimensions:="50 x 70 cm"
$artwork.listPriceCents:=82000
$artwork.commissionBps:=2500
$artwork.provenance:="Consigned directly by the artist, October 2026."
$artwork.imageName:="nightorchard.svg.png"
$artwork.createdDate:=$today-45
$s:=$artwork.save()
If (Not($s.success))
	CANCEL TRANSACTION
	$result.message:="artwork 4: "+String($s.statusText)
	return $result
End if

// 5. Glacier Field Notes
$artwork:=ds.Artworks.new()
$artwork.title:="Glacier Field Notes"
$artwork.artist:=$tomas
$artwork.year:=2023
$artwork.medium:="Giclee print, edition of 8"
$artwork.dimensions:="70 x 50 cm"
$artwork.listPriceCents:=54000
$artwork.commissionBps:=4000
$artwork.provenance:="Consigned by the artist; edition 3 of 8."
$artwork.imageName:="glacier.svg.png"
$artwork.createdDate:=$today-70
$s:=$artwork.save()
If (Not($s.success))
	CANCEL TRANSACTION
	$result.message:="artwork 5: "+String($s.statusText)
	return $result
End if

// 6. Aurora Archive
$artwork:=ds.Artworks.new()
$artwork.title:="Aurora Archive"
$artwork.artist:=$tomas
$artwork.year:=2025
$artwork.medium:="Mixed media on panel"
$artwork.dimensions:="100 x 100 cm"
$artwork.listPriceCents:=125000
$artwork.commissionBps:=4000
$artwork.provenance:="Consigned directly by the artist, December 2026."
$artwork.imageName:="aurora.svg.png"
$artwork.createdDate:=$today-10
$s:=$artwork.save()
If (Not($s.success))
	CANCEL TRANSACTION
	$result.message:="artwork 6: "+String($s.statusText)
	return $result
End if

// ---- Placement -----------------------------------------------------------
var $placement : cs.PlacementsEntity:=ds.Placements.new()
$placement.artwork:=$garden
$placement.exhibition:=$winter
$placement.wallLabel:="North wall - 02"
$placement.placedDate:=$today-7
$s:=$placement.save()
If (Not($s.success))
	CANCEL TRANSACTION
	$result.message:="placement: "+String($s.statusText)
	return $result
End if

// ---- Historic sale -------------------------------------------------------
var $sale : cs.SalesEntity:=ds.Sales.new()
$sale.artwork:=$soldArtwork
$sale.buyerName:="Private collection, Lisbon"
$sale.saleDate:=$today-380
$sale.grossCents:=240000
$sale.commissionBps:=3000
$sale.commissionCents:=72000
$sale.proceedsCents:=168000
$s:=$sale.save()
If (Not($s.success))
	CANCEL TRANSACTION
	$result.message:="sale: "+String($s.statusText)
	return $result
End if

VALIDATE TRANSACTION
$result.success:=True
$result.message:="Sample gallery seeded."
return $result
