//%attributes = {"invisible":true}
// Regression suite for a FRESH, EMPTY data file. Run headlessly:
//   tool4d --project <project> --startup-method=Gallery_SelfTest \
//          --data <new.4DD> --create-data --skip-onstartup
// It seeds the demo gallery, exercises empty state, invalid input, the
// acceptance scenario and tutorial state, then writes selftest.json next to
// the project. Use a scratch data file: this suite records a real sale.

var $checks : Collection:=New collection()

// ---- Empty store, before any seed ---------------------------------------
var $stats : Object:=Gallery_Stats()
$checks.push(New object("name"; "empty store has no available works"; "pass"; ($stats.availableText="0")))
$checks.push(New object("name"; "empty store has an empty wall"; "pass"; (Gallery_WallRows().length=0)))
$checks.push(New object("name"; "empty store has no exhibition choices"; "pass"; (Gallery_ExhibitionRows().length=0)))
var $statement : Object:=Gallery_StatementData()
$checks.push(New object("name"; "empty statement totals zero"; "pass"; (($statement.totalWorksText="0") & ($statement.totalGrossText="$0.00") & ($statement.totalProceedsText="$0.00"))))

// ---- First launch seed and idempotency ----------------------------------
Gallery_Bootstrap
var $artworkCount : Integer:=ds.Artworks.all().length
$checks.push(New object("name"; "seed inserts six artworks"; "pass"; ($artworkCount=6)))
$checks.push(New object("name"; "seed inserts three artists"; "pass"; (ds.Artists.all().length=3)))
$checks.push(New object("name"; "seed inserts two exhibitions"; "pass"; (ds.Exhibitions.all().length=2)))
Gallery_Bootstrap
$checks.push(New object("name"; "second bootstrap does not duplicate artworks"; "pass"; (ds.Artworks.all().length=6)))
var $initial : Object:=Gallery_Stats()
$checks.push(New object("name"; "seed starts with five available works"; "pass"; ($initial.availableText="5")))
$checks.push(New object("name"; "seed starts with one work on the wall"; "pass"; ($initial.onWallText="1")))
$checks.push(New object("name"; "seed starts with one historic sale"; "pass"; ($initial.soldText="1")))

var $low : cs.ArtworksEntity:=ds.Artworks.query("title = :1"; "Low Tide, Station IV").first()
var $night : cs.ArtworksEntity:=ds.Artworks.query("title = :1"; "Night Orchard").first()
var $winter : cs.ExhibitionsEntity:=ds.Exhibitions.query("title = :1"; "Winter Light").first()

// ---- Invalid input is rejected without writing ---------------------------
var $r : Object:=Gallery_RecordSale($low.ID; 0; 3000; "Invalid Test")
$checks.push(New object("name"; "zero sale amount is rejected"; "pass"; (Not($r.success))))
$r:=Gallery_RecordSale($low.ID; -100; 3000; "Invalid Test")
$checks.push(New object("name"; "negative sale amount is rejected"; "pass"; (Not($r.success))))
$r:=Gallery_RecordSale($low.ID; 100000; 10001; "Invalid Test")
$checks.push(New object("name"; "commission above 100 percent is rejected"; "pass"; (Not($r.success))))
$r:=Gallery_RecordSale($low.ID; 100000; -1; "Invalid Test")
$checks.push(New object("name"; "negative commission is rejected"; "pass"; (Not($r.success))))
$r:=Gallery_RecordSale($low.ID; 100000; 3000; "   ")
$checks.push(New object("name"; "blank buyer is rejected"; "pass"; (Not($r.success))))
$r:=Gallery_RecordSale(999999; 100000; 3000; "Invalid Test")
$checks.push(New object("name"; "unknown artwork sale is rejected"; "pass"; (Not($r.success))))
$r:=Gallery_PlaceArtwork($low.ID; 0; "Test wall")
$checks.push(New object("name"; "placement without an exhibition is rejected"; "pass"; (Not($r.success))))
$r:=Gallery_PlaceArtwork(999999; $winter.ID; "Test wall")
$checks.push(New object("name"; "placement of an unknown artwork is rejected"; "pass"; (Not($r.success))))
$checks.push(New object("name"; "rejected calls leave no sale or placement"; "pass"; ((ds.Sales.all().length=1) & (ds.Placements.all().length=1))))

// ---- The acceptance workflow --------------------------------------------
var $placeLow : Object:=Gallery_PlaceArtwork($low.ID; $winter.ID; "North wall - 04")
var $placeNight : Object:=Gallery_PlaceArtwork($night.ID; $winter.ID; "East wall - 01")
$checks.push(New object("name"; "Low Tide, Station IV is placed in Winter Light"; "pass"; ($placeLow.success & $placeNight.success)))
var $repeatPlace : Object:=Gallery_PlaceArtwork($low.ID; $winter.ID; "North wall - 04")
$checks.push(New object("name"; "a duplicate placement is rejected"; "pass"; (Not($repeatPlace.success))))
var $afterPlace : Object:=Gallery_Stats()
$checks.push(New object("name"; "placing works leaves the available count at five"; "pass"; ($afterPlace.availableText="5")))
$checks.push(New object("name"; "three works are now on the wall"; "pass"; ($afterPlace.onWallText="3")))

var $sale : Object:=Gallery_RecordSale($low.ID; 100000; 3000; "Trial Buyer")
$checks.push(New object("name"; "USD 1,000 sale records with 30 percent commission"; "pass"; ($sale.success & ($sale.commissionCents=30000) & ($sale.proceedsCents=70000))))
$checks.push(New object("name"; "the recorded split is exactly 300 and 700 dollars"; "pass"; (($sale.commissionCents=30000) & ($sale.proceedsCents=70000))))
var $secondSale : Object:=Gallery_RecordSale($low.ID; 100000; 3000; "Second Buyer")
$checks.push(New object("name"; "a second sale of the sold work is rejected"; "pass"; (Not($secondSale.success))))
var $afterSale : Object:=Gallery_Stats()
$checks.push(New object("name"; "available count falls to four after the sale"; "pass"; ($afterSale.availableText="4")))
$checks.push(New object("name"; "on-wall count falls to two after the sale"; "pass"; ($afterSale.onWallText="2")))
$checks.push(New object("name"; "sold count rises to two"; "pass"; ($afterSale.soldText="2")))
$checks.push(New object("name"; "only two sale rows exist"; "pass"; (ds.Sales.all().length=2)))

// Statement for Mira Okonkwo: the historic USD 2,400 sale plus this USD 1,000 sale.
var $afterStatement : Object:=Gallery_StatementData()
$checks.push(New object("name"; "statement shows two works, 3,400 gross, 1,020 commission, 2,380 proceeds"; "pass"; (($afterStatement.totalWorksText="2") & ($afterStatement.totalGrossText="$3,400.00") & ($afterStatement.totalCommissionText="$1,020.00") & ($afterStatement.totalProceedsText="$2,380.00"))))
var $miraRow : Object
For each ($miraRow; $afterStatement.artists)
	If ($miraRow.name="Mira Okonkwo")
		$checks.push(New object("name"; "Mira Okonkwo's artist row matches the statement"; "pass"; (($miraRow.worksText="2 work(s)") & ($miraRow.grossText="$3,400.00") & ($miraRow.proceedsText="$2,380.00"))))
	End if
End for each

var $detail : Object:=Gallery_Detail($low.ID)
$checks.push(New object("name"; "the sold work is marked SOLD and cannot be sold again"; "pass"; (($detail.statusLabel="SOLD") & (Not($detail.canSell)))))
$checks.push(New object("name"; "the sold work cannot be placed again"; "pass"; (Not($detail.canPlace))))
$checks.push(New object("name"; "the sale history shows the exact split"; "pass"; (Position("$700.00"; String($detail.saleText))>0)))

// ---- Artwork intake ------------------------------------------------------
var $artistsForIntake : Collection:=Gallery_ArtistRows()
$checks.push(New object("name"; "intake offers all seeded artists"; "pass"; ($artistsForIntake.length=3)))
var $tomas : cs.ArtistsEntity:=ds.Artists.query("name = :1"; "Tomas Beck").first()
var $bad := Gallery_CreateArtwork("   "; $tomas.ID; 2026; "Ink on paper"; "40 x 50 cm"; 55000; 3000; "Test")
$checks.push(New object("name"; "intake rejects a blank title"; "pass"; (Not($bad.success))))
$bad:=Gallery_CreateArtwork("Harbour Study"; 0; 2026; "Ink on paper"; "40 x 50 cm"; 55000; 3000; "Test")
$checks.push(New object("name"; "intake requires an artist"; "pass"; (Not($bad.success))))
$bad:=Gallery_CreateArtwork("Harbour Study"; $tomas.ID; 99; "Ink on paper"; "40 x 50 cm"; 55000; 3000; "Test")
$checks.push(New object("name"; "intake rejects an invalid year"; "pass"; (Not($bad.success))))
$bad:=Gallery_CreateArtwork("Harbour Study"; $tomas.ID; 2026; "   "; "40 x 50 cm"; 55000; 3000; "Test")
$checks.push(New object("name"; "intake requires a medium"; "pass"; (Not($bad.success))))
$bad:=Gallery_CreateArtwork("Harbour Study"; $tomas.ID; 2026; "Ink on paper"; "   "; 55000; 3000; "Test")
$checks.push(New object("name"; "intake requires dimensions"; "pass"; (Not($bad.success))))
$bad:=Gallery_CreateArtwork("Harbour Study"; $tomas.ID; 2026; "Ink on paper"; "40 x 50 cm"; -1; 3000; "Test")
$checks.push(New object("name"; "intake rejects an invalid price"; "pass"; (Not($bad.success))))
$bad:=Gallery_CreateArtwork("Harbour Study"; $tomas.ID; 2026; "Ink on paper"; "40 x 50 cm"; 55000; 10001; "Test")
$checks.push(New object("name"; "intake rejects an invalid commission"; "pass"; (Not($bad.success))))
$checks.push(New object("name"; "failed intake attempts write no artworks"; "pass"; (ds.Artworks.all().length=6)))
var $newWork : Object:=Gallery_CreateArtwork("Harbour Study"; $tomas.ID; 2026; "Ink on paper"; "40 x 50 cm"; 55000; 3000; "Consigned directly by the artist, December 2026.")
$checks.push(New object("name"; "a valid artwork is added and available"; "pass"; ($newWork.success & ($newWork.artworkID>0))))
$checks.push(New object("name"; "intake raises the available count to five"; "pass"; (Gallery_Stats().availableText="5")))
var $newDetail : Object:=Gallery_Detail($newWork.artworkID)
$checks.push(New object("name"; "the new work starts available and sellable"; "pass"; (($newDetail.statusLabel="AVAILABLE") & $newDetail.canSell & $newDetail.canPlace)))
$checks.push(New object("name"; "the new work receives the placeholder image"; "pass"; ($newDetail.thumb#Null)))
$checks.push(New object("name"; "intake does not disturb existing sales"; "pass"; (ds.Sales.all().length=2)))

// ---- Tutorial progress is separate from business records ----------------
var $tutorial : Object:=Gallery_TutorialSet(2; False)
$tutorial:=Gallery_TutorialGet()
$checks.push(New object("name"; "tutorial position persists"; "pass"; (($tutorial.step=2) & (Not($tutorial.done)))))
$tutorial:=Gallery_TutorialSet(0; True)
$tutorial:=Gallery_TutorialGet()
$checks.push(New object("name"; "tutorial can be skipped and replayed"; "pass"; (($tutorial.step=0) & $tutorial.done)))
$checks.push(New object("name"; "tutorial state does not alter business rows"; "pass"; ((ds.Artworks.all().length=7) & (ds.Sales.all().length=2) & (ds.Placements.all().length=3))))

// ---- Summary -------------------------------------------------------------
var $passed : Integer:=0
var $failed : Integer:=0
var $check : Object
For each ($check; $checks)
	If (Bool($check.pass))
		$passed:=$passed+1
	Else
		$failed:=$failed+1
		$check.failed:=True
	End if
End for each
var $report : Object:=New object("suite"; "Gallery_SelfTest"; "passed"; $passed; "failed"; $failed; "pass"; ($failed=0); "checks"; $checks; "testedAt"; String(Current date)+" "+String(Current time))
File("/PACKAGE/selftest.json").setText(JSON Stringify($report; *))
If (Application info.headless)
	QUIT 4D
End if
