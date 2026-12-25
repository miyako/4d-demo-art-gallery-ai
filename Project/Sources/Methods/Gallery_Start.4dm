// Opens the exhibition wall after ensuring the sample gallery exists.
Gallery_Bootstrap
var $window : Integer
$window:=Open form window("GalleryWall"; Plain form window)
// Keep the form's own size and only position the window. Sizing the window
// by hand would crop a 1360-point wall inside a wider title bar.
var $left; $top; $right; $bottom : Integer
GET WINDOW RECT($left; $top; $right; $bottom; $window)
SET WINDOW RECT(60; 60; 60+($right-$left); 60+($bottom-$top); $window)
DIALOG("GalleryWall"; New object)
CLOSE WINDOW($window)
