//%attributes = {"invisible":true}
#DECLARE($cents : Integer) -> $text : Text
// Plain editable decimal for a money field: 100000 -> "1000.00".
// Kept separate from Gallery_CentsText, which adds the "$" display symbol.
var $abs : Integer:=$cents
If ($abs<0)
	$abs:=-$abs
End if
var $fraction : Integer:=$abs%100
var $fractionText : Text:=String($fraction)
If ($fraction<10)
	$fractionText:="0"+$fractionText
End if
$text:=String($abs\100)+"."+$fractionText
