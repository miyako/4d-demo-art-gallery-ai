//%attributes = {"invisible":true}
// Builds the commission statement from persisted sales. Nothing is cached:
// reopening the application recomputes the same numbers from the data file.
#DECLARE() -> $out : Object
var $data : Object:=New object("artists"; New collection(); "details"; New object(); "totalGrossText"; "$0.00"; "totalCommissionText"; "$0.00"; "totalProceedsText"; "$0.00"; "totalWorksText"; "0")

var $sales : cs.SalesSelection:=ds.Sales.all().orderBy("saleDate desc")
var $gross : Object:=New object()
var $commission : Object:=New object()
var $proceeds : Object:=New object()
var $works : Object:=New object()
var $names : Object:=New object()
var $details : Object:=New object()
var $totalGross : Integer:=0
var $totalCommission : Integer:=0
var $totalProceeds : Integer:=0

var $sale : cs.SalesEntity
For each ($sale; $sales)
	var $artist : cs.ArtistsEntity:=$sale.artwork.artist
	var $key : Text:="0"
	var $name : Text:="Unknown artist"
	If ($artist#Null)
		$key:=String($artist.ID)
		$name:=$artist.name
	End if
	If ($gross[$key]=Null)
		$gross[$key]:=0
		$commission[$key]:=0
		$proceeds[$key]:=0
		$works[$key]:=0
		$names[$key]:=$name
		$details[$key]:=New collection()
	End if
	$gross[$key]:=$gross[$key]+$sale.grossCents
	$commission[$key]:=$commission[$key]+$sale.commissionCents
	$proceeds[$key]:=$proceeds[$key]+$sale.proceedsCents
	$works[$key]:=$works[$key]+1
	$totalGross:=$totalGross+$sale.grossCents
	$totalCommission:=$totalCommission+$sale.commissionCents
	$totalProceeds:=$totalProceeds+$sale.proceedsCents

	var $detail : Object:=New object()
	$detail.title:=$sale.artwork.title
	$detail.artistName:=$name
	$detail.saleDateText:=Gallery_DateText($sale.saleDate)
	$detail.buyer:=$sale.buyerName
	$detail.grossText:=Gallery_CentsText($sale.grossCents)
	$detail.commissionText:=Gallery_CentsText($sale.commissionCents)
	$detail.proceedsText:=Gallery_CentsText($sale.proceedsCents)
	$detail.rateText:=Gallery_BpsText($sale.commissionBps)
	$details[$key].push($detail)
End for each

var $rows : Collection:=New collection()
var $artistKey : Text
For each ($artistKey; $names)
	$rows.push(New object("ID"; Num($artistKey); "name"; $names[$artistKey]; "worksText"; String($works[$artistKey])+" work(s)"; "grossText"; Gallery_CentsText($gross[$artistKey]); "commissionText"; Gallery_CentsText($commission[$artistKey]); "proceedsText"; Gallery_CentsText($proceeds[$artistKey])))
End for each
$rows:=$rows.orderBy("name asc")

$data.artists:=$rows
$data.details:=$details
$data.totalGrossText:=Gallery_CentsText($totalGross)
$data.totalCommissionText:=Gallery_CentsText($totalCommission)
$data.totalProceedsText:=Gallery_CentsText($totalProceeds)
$data.totalWorksText:=String($sales.length)
return $data
