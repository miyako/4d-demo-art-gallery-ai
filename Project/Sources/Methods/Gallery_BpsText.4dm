//%attributes = {"invisible":true}
#DECLARE($bps : Integer) -> $text : Text
// Formats integer basis points as a percentage: 3000 -> 30%.
var $whole : Integer:=$bps\100
var $fraction : Integer:=$bps%100
If ($fraction=0)
	$text:=String($whole)+"%"
Else
	var $fractionText : Text
	If ($fraction<10)
		$fractionText:="0"+String($fraction)
	Else
		$fractionText:=String($fraction)
	End if
	$text:=String($whole)+"."+$fractionText+"%"
End if
