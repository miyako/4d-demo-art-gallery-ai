//%attributes = {"invisible":true}
// Exhibition choices for the placement form.
#DECLARE() -> $out : Collection
var $rows : Collection:=New collection()
var $exhibitions : cs.ExhibitionsSelection:=ds.Exhibitions.all().orderBy("startDate desc")
var $exhibition : cs.ExhibitionsEntity
For each ($exhibition; $exhibitions)
	$rows.push(New object("ID"; $exhibition.ID; "title"; $exhibition.title; "venue"; $exhibition.venue; "datesText"; Gallery_DateText($exhibition.startDate)+" to "+Gallery_DateText($exhibition.endDate); "note"; $exhibition.note; "placedText"; String($exhibition.placements.length)+" work(s) on the wall"))
End for each
return $rows
