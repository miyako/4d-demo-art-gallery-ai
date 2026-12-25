//%attributes = {"invisible":true}
// Called once from On Startup. Seeds the sample gallery only when the data
// file is empty and has never been seeded by this application.

var $marker : 4D.File:=File("/DATA/gallery_seed.json")
If ($marker.exists)
	var $state : Object
	$state:=JSON Parse($marker.getText())
	If (String($state.version)="1")
		return
	End if
End if

var $artists : cs.ArtistsSelection:=ds.Artists.all()
var $artworks : cs.ArtworksSelection:=ds.Artworks.all()
var $exhibitions : cs.ExhibitionsSelection:=ds.Exhibitions.all()
var $placements : cs.PlacementsSelection:=ds.Placements.all()
var $sales : cs.SalesSelection:=ds.Sales.all()

If (($artists.length=0) & ($artworks.length=0) & ($exhibitions.length=0) & ($placements.length=0) & ($sales.length=0))
	var $seeded : Object:=Gallery_SeedDemo()
	If (Not($seeded.success))
		ALERT("Atelier Seven could not seed its sample data: "+String($seeded.message))
		return
	End if
Else
	// Existing records the seed did not create: never touch them.
End if

var $record : Object:=New object("version"; "1"; "seededOn"; String(Current date))
$marker.setText(JSON Stringify($record))
