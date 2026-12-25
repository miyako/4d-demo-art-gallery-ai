// Opens the exhibition wall after ensuring the sample gallery exists.
Gallery_Bootstrap
var $window : Integer
$window:=Open form window("GalleryWall"; Plain form window)
SET WINDOW RECT(60; 60; 1380; 900)
DIALOG("GalleryWall"; New object)
CLOSE WINDOW($window)
