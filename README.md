# openscad-rocket-fins

Easily create a custom fin assembly for model rockets that can be 3D printed

Written in OpenSCAD (https://www.openscad.org/)  

## Usage
Download the rocket_fins.scad file and open it in OpenSCAD. Edit the variables at the top of the file to suit your needs and hit F5 to preview it. Once happy File -> Export -> Export as STL to get an STL file out ready for slicing.

## Variables

### Fins
* $finNumber - the number of fins you require
* $finThickness - thickness in mm of the fins
* $finHeight - total height in mm of the fins at the point where it joins the cylindrical body
* $finWidth - length in mm of the bottom edge of the fins, measured out from the outside of the body.
* $finCornerRadius - radius in mm on the outer tip and top of the fins. 0 gives sharp corners. The fins keep their full height where they meet the body and leave it at 90 degrees, and the bottom corner against the body always stays sharp.
* $finOffsetFromBottom - measurement in mm from bottom of cylindrical body to bottom of the fins.
* $finAngle - cant angle in degrees, which makes the rocket spin. Positive and negative angles spin opposite ways. The fins pivot about the middle of their height. The whole bottom of each fin sits flat at $finOffsetFromBottom, and the fin is lengthened slightly along its slope to make up for it, so the top of the fin ends up $finHeight x cos(angle) above its bottom. The fin root follows the curve of the body at any angle so the fins always stay attached. The largest angle allowed depends on the fin height, fin thickness and body diameter; if you go over it, OpenSCAD stops with an error telling you the maximum for your current settings.

### Body cylinder
The cylinderDiameter is the ID (Inner Diameter) of the cylinder in mm, so if the rocket you are using is 40mm then this needs to be something like 40.2 mm to slide over it.
* $cylinderDiameter - ID (Inner Diameter) of the cylinder in mm
* $cylinderHeight - cylinder height in mm
* $wallThickness - cylinder wall thickness in mm
