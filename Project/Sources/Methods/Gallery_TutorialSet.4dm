//%attributes = {"invisible":true}
#DECLARE($step : Integer; $done : Boolean) -> $state : Object
// Persists the tutorial position in the data folder, never in business tables.
$state:=New object("step"; $step; "done"; $done)
var $file : 4D.File:=File("/DATA/tutorial.json")
$file.setText(JSON Stringify($state))
return $state
