// Rocket Fin Maker

// Fins
$finNumber = 5;
$finThickness = 2;
$finHeight = 70;
$finWidth = 45;
$finCornerRadius = 1; // 0 = sharp corners
$finOffsetFromBottom = 0;
$finAngle = 10; // Cant angle in degrees, pivoting about half the fin height

// Body cylinder
// This is defined by inner cylinder, so if the rocket is 40mm then this needs to be something like 40.2mm
$cylinderDiameter = 40.2;
$cylinderHeight = 80; //
$wallThickness = 1;

// *******************************************************************

// Leave these variables alone!
$fn=100;
$cylinderRadius = $cylinderDiameter/2;
$cylinderOuterRadius = $cylinderRadius + $wallThickness;
$incrementDegrees = 360/$finNumber;

// Tilting the fin also tilts its thickness, so one bottom corner sits lower
// than the other by finThickness*sin(angle). The fin is lowered until the
// higher corner touches the bottom and the lower one is trimmed off, so the
// whole bottom of the fin sits flat. To keep the top of the fin where it
// would otherwise be, the fin is made longer along its slope by
// halfThickness*tan(angle). At 0 degrees this adds nothing.
$finHalfThickness = $finThickness/2;
function finExtra(a) = $finHalfThickness*abs(tan(a));
function finLength(a) = $finHeight + finExtra(a);

// The fin is canted about a line running straight out from the body at half
// the fin's length, so the top and bottom of its root edge each swing sideways
// by up to (length/2)*sin(angle), plus half the thickness. A point that far
// sideways is only inside the bore if its radial position is at most
// sqrt(r^2 - sideways^2), so start the fin's root tab there. Everything
// inside the bore is cut away later, so the fin always passes fully
// through the wall and never floats off the surface.
function finSideways(a) = finLength(a)/2*abs(sin(a)) + $finHalfThickness*abs(cos(a));

$finLength = finLength($finAngle);
$finHalfLength = $finLength/2;
$finSideways = finSideways($finAngle);

// Largest angle that passes the check above for the current settings.
// finSideways grows steadily with the angle, so halve the range 40 times to
// find where it reaches the bore radius. If it never does below 89 degrees
// there's no practical limit.
function maxFinAngle(lo=0, hi=89, steps=40) =
    steps == 0 ? lo
    : finSideways((lo+hi)/2) < $cylinderRadius
        ? maxFinAngle((lo+hi)/2, hi, steps-1)
        : maxFinAngle(lo, (lo+hi)/2, steps-1);

assert($finSideways < $cylinderRadius,
    str("Fin angle too large: with this fin height, fin thickness and body diameter the most it can be is ",
        floor(maxFinAngle()*10)/10, " degrees (either way)"));
$finRootX = sqrt($cylinderRadius*$cylinderRadius - $finSideways*$finSideways) - 0.01;

assert($finCornerRadius >= 0, "Fin corner radius can't be negative");
assert($finCornerRadius*2 < min($finWidth, $finHeight),
    "Fin corner radius is too large for the fin size");

$bottomZ = -$cylinderHeight/2;

difference() {
    union() {
        // Outer Cylinder
        cylinder(h=$cylinderHeight, r=$cylinderOuterRadius, center=true);

        // Fins, with the lower corner of each fin's bottom trimmed off so the
        // whole bottom of the fin is flat
        intersection() {
            for (a = [0:$finNumber-1]) {
                rotate([0,0,a*$incrementDegrees]) createFin();
            }
            translate([0,0,$bottomZ+$finOffsetFromBottom])
                cylinder(h=$cylinderHeight*10, r=($cylinderOuterRadius+$finWidth)*2);
        }
    }

    // Inner Cylinder - cuts the bore and trims the fin root tabs
    cylinder(h=$cylinderHeight*20, r=$cylinderRadius, center=true);
}

module createFin() {
    // Canting about the middle lifts the bottom edge by
    // halfLength*(1-cos(angle)), and the tilted thickness lifts one bottom
    // corner a further halfThickness*sin(angle). Move the fin down by both so
    // that higher corner sits at $finOffsetFromBottom.
    drop = $finHalfLength*(1-cos($finAngle)) + $finHalfThickness*abs(sin($finAngle));
    translate([0,0,$bottomZ+$finOffsetFromBottom-drop])
        rotate([90,0,0])            // fin's local Y becomes world Z (up)
            translate([0,$finHalfLength,0])
                rotate([$finAngle,0,0]) // cant about the radial axis at half the fin's length
                    translate([0,-$finHalfLength,0])
                        linear_extrude(height=$finThickness, center=true)
                            fin2D();
}

// Where the canted fin plane crosses the outside of the tube, as a radial
// position at height v up the fin. The fin is tilted about its middle, so the
// further from the middle you go the further sideways it is and the further in
// it meets the curved wall. Uses the fin face that swings out furthest so
// neither face pokes out of the body.
function surfaceX(v) =
    sqrt(pow($cylinderOuterRadius, 2)
         - pow(abs(v-$finHalfLength)*abs(sin($finAngle)) + $finHalfThickness*abs(cos($finAngle)), 2));

// Centre of a circle of radius r that sits snugly in the corner at p, whose
// two edges run towards points a and b.
function cornerCentre(p, a, b, r) =
    let(u1 = (a-p)/norm(a-p),
        u2 = (b-p)/norm(b-p),
        half = acos(u1*u2)/2)
    p + (u1+u2)/norm(u1+u2) * (r/sin(half));

// 2D fin profile: X is radial distance from the body axis, Y is height.
module fin2D() {
    r = $finCornerRadius;
    root = [surfaceX(0), 0];                         // bottom of the root edge, on the body
    top  = [surfaceX($finLength), $finLength];       // top of the root edge, on the body
    tip  = [$cylinderOuterRadius+$finWidth, 0];      // outer tip of the fin

    if (r > 0) {
        // Top circle sits straight below the top of the root edge, so the fin
        // keeps its full height at the body and leaves it at 90 degrees. The
        // half of the circle on the body side is hidden inside the wall.
        topCentre = top - [0, r];
        tipCentre = cornerCentre(tip, root, top, r);

        // Exposed fin: rounded tip and top, sharp corner at the bottom of the root
        hull() {
            translate(root) square(0.01);
            translate(topCentre) circle(r=r);
            translate(tipCentre) circle(r=r);
        }
        rootTab(root, top);
    } else {
        polygon([root, tip, top]);
        rootTab(root, top);
    }
}

// Fills from inside the bore out to the fin's root edge, from the bottom up to
// height `to`. The root edge runs straight between two points on the tube's
// outer surface, so it stays inside the curved wall the whole way and the tab
// never shows on the outside. The part inside the bore is cut away later.
module rootTab(from, to) {
    polygon([[$finRootX, 0], from + [0.01, 0], to + [0.01, 0], [$finRootX, to[1]]]);
}
