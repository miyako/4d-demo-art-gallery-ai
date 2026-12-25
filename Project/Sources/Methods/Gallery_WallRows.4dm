//%attributes = {"invisible":true}
// Collection of row objects for the exhibition wall list box.
#DECLARE() -> $out : Collection
var $rows : Collection:=New collection()
var $artworks : cs.ArtworksSelection:=ds.Artworks.all().orderBy("title asc")
var $artwork : cs.ArtworksEntity
For each ($artwork; $artworks)
	$rows.push(Gallery_Detail($artwork.ID))
End for each
return $rows
