//%attributes = {"invisible":true}
// Collection of artist rows used by the intake form's chooser.
#DECLARE() -> $out : Collection
var $rows : Collection:=New collection()
var $artists : cs.ArtistsSelection:=ds.Artists.all().orderBy("name asc")
var $artist : cs.ArtistsEntity
For each ($artist; $artists)
	$rows.push(New object("ID"; $artist.ID; "name"; $artist.name; "country"; $artist.country; "worksText"; String($artist.artworks.length)+" on file"))
End for each
return $rows
