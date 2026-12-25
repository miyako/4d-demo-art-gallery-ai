//%attributes = {"invisible":true}
// Counts recomputed from the live records: available = no sale record.
#DECLARE() -> $out : Object
var $stats : Object:=New object("availableText"; "0"; "onWallText"; "0"; "soldText"; "0"; "totalText"; "0")
var $available : Integer:=0
var $onWall : Integer:=0
var $sold : Integer:=0
var $total : Integer:=0
var $artworks : cs.ArtworksSelection:=ds.Artworks.all()
var $artwork : cs.ArtworksEntity
For each ($artwork; $artworks)
	$total:=$total+1
	If ($artwork.sales.length=0)
		$available:=$available+1
		If ($artwork.placements.length>0)
			$onWall:=$onWall+1
		End if
	Else
		$sold:=$sold+1
	End if
End for each
$stats.availableText:=String($available)
$stats.onWallText:=String($onWall)
$stats.soldText:=String($sold)
$stats.totalText:=String($total)
return $stats
