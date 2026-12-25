//%attributes = {"invisible":true}
#DECLARE($cents : Integer) -> $text : Text
// Formats integer cents as $1,234.56 without floating point money.
var $sign : Text:=""
var $abs : Integer:=$cents
If ($abs<0)
	$sign:="-"
	$abs:=-$abs
End if
var $whole : Integer:=$abs\100
var $fraction : Integer:=$abs%100
var $wholeText : Text:=String($whole)
var $grouped : Text:=""
While (Length($wholeText)>3)
	$grouped:=","+Substring($wholeText; Length($wholeText)-2)+$grouped
	$wholeText:=Substring($wholeText; 1; Length($wholeText)-3)
End while
$grouped:=$wholeText+$grouped
var $fractionText : Text
If ($fraction<10)
	$fractionText:="0"+String($fraction)
Else
	$fractionText:=String($fraction)
End if
$text:="$"+$sign+$grouped+"."+$fractionText
