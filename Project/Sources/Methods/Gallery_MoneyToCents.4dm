//%attributes = {"invisible":true}
#DECLARE($text : Text) -> $cents : Integer
// Parses a decimal string into integer hundredths. "$1,000.50" -> 100050.
// Returns -1 for anything that is not a plain non-negative amount with up to
// two decimal places. Also used for commission percent ("30" -> 3000 bps).
$cents:=-1
var $clean : Text:=Replace string($text; ","; "")
$clean:=Replace string($clean; "$"; "")
$clean:=Replace string($clean; "USD"; "")
$clean:=Replace string($clean; "%"; "")
$clean:=Trim($clean)
If ($clean="")
	return -1
End if
If (Substring($clean; 1; 1)="-")
	return -1
End if
var $parts : Collection:=Split string($clean; ".")
If ($parts.length>2)
	return -1
End if
var $whole : Text:=$parts[0]
If ($whole="")
	$whole:="0"
End if
If (Not(Match regex("^[0-9]+$"; $whole)))
	return -1
End if
var $fraction : Text:=""
If ($parts.length=2)
	$fraction:=$parts[1]
	If (Not(Match regex("^[0-9]{1,2}$"; $fraction)))
		return -1
	End if
End if
While (Length($fraction)<2)
	$fraction:=$fraction+"0"
End while
$cents:=(Num($whole)*100)+Num($fraction)
