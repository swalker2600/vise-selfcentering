/*
    Self-centering vise

    A vise where both jaws move in or out together. These vises are the most
    useful tools I own, and I have four of them that I use all the time. They
    are not as strong as a steel vise, but I'm not using them to bend pipe. I
    mainly use them to hold small circuit boards, MCUs or power connectors
    while soldering. Being plastic, I don't have to worry about them shorting
    something out.

    You can set the length, width, screw diameter, thread pitch, etc. below.

    The drive screw has both left-hand and right-hand threads. One jaw has a
    left-hand thread and the other a right-hand thread, so when assembled the
    jaws move in opposite directions on the same screw.

    The drive screw is printed in two halves, flat side down. You don't need to
    glue it together: hold the two halves together while you thread the jaws
    on. The screw is held together at both ends and by the jaws. A two-part
    screw printed flat like this is much stronger than one printed vertically,
    which will break at the layer lines with any pulling or sideways force.

    The vise is put together with 4 or 6 M3x25 screws. The knob is tapered and
    you just push it on.

    Requires BOSL2: https://github.com/BelfrySCAD/BOSL2

    copyright 2026 by steve walker
    released under the GNU GPL v3
*/

include <BOSL2/std.scad>
include <BOSL2/screws.scad>

// =============================================================================
// Settings
// =============================================================================

// What to render:
//   "layout"      all parts laid out for printing
//   "assembly"    the vise put together (preview only), see explode
//   "body"        vise body
//   "nut_left"    jaw with the left-hand thread
//   "nut_right"   jaw with the right-hand thread
//   "endcap_knob" end cap on the knob side (through hole for the screw)
//   "endcap_back" end cap on the far side (blind hole, or through hole with doubleKnob)
//   "screw"       both halves of the drive screw
//   "knob"        push-on knob (print two with doubleKnob)
//   "wirejaws"    optional wire-holding jaw add-ons (both styles)
part = "layout";

wirejaws = false;   // add the wire jaw add-ons to the "layout" plate
debug    = false;   // echo derived sizes and ghost the screw end bearings
explode  = 0;       // "assembly" only: spread the parts apart by this many mm (try 30)

$fn = 90;

/* [Size] */
length = 95;        // length of the body (jaw travel)
width  = 40;        // width of the body and jaws
chamfer = 2;        // 45 degree chamfer on outside edges

/* [Drive screw] */
dia    = 16;        // diameter of the acme screw
pitch  = 4;
starts = 4;
collarH = 2;        // collar on the knob end of the screw
doubleKnob = false; // put a knob on both ends of the screw

/* [Jaw slide (dovetail wedge)] */
wHeight = 8;        // height of each wedge
wW1     = 25;       // narrow width of the wedge
wW2     = 35;       // wide width of the wedge
slop    = 0.5;      // clearance between the jaws and the body slot

/* [Hardware and fixed sizes] */
ws         = 3.2;   // minimum wall thickness
m3Hole     = 2.8;   // M3 hole that the screws thread into
baseWings  = 25;    // extra width of the mounting flange on the body and end caps
baseThick  = 10;    // thickness of the mounting flange
capThick   = 10;    // thickness of the end caps

// =============================================================================
// Derived values
// =============================================================================

shaftdia = dia - pitch;             // root diameter of the screw, also the hex drive
wDiff    = wW2 - wW1;
height   = dia + wDiff;             // overall height of the body
wAH      = height - wHeight*2;      // height of the straight section between the wedges
iw       = min(wW1, wW2);           // narrowest part of the slot

assert(wW1 >= dia);
assert(dia < height - ws*2);

if (debug) {
    echo("ah: ", wAH);
    echo("holes: ", (width - iw)/2 + iw);
    echo("iw: ", iw);
    echo("shaftdia: ", shaftdia);
}

// =============================================================================
// Output
// =============================================================================

span = width + 10;                  // x offset of the screw halves on the plate
nutY = length/2 + wHeight*2 + wAH;  // y offset of the nuts on the plate

if (part == "layout") {
    printBody();

    translate([ width/2 + 1, nutY, 0]) printNut(lefthand = true);
    translate([-width/2 - 1, nutY, 0]) printNut(lefthand = false);

    translate([width*2 + dia, -height/2 - 5, 0]) printEndCap(knobside = doubleKnob);
    translate([width*2 + dia,  height/2 + 5, 0]) printEndCap(knobside = true);

    translate([0, -length/2 - dia, 0]) viseKnob();
    if (doubleKnob)
        translate([height + 5, -length/2 - dia, 0]) viseKnob();

    printScrew();

    if (wirejaws) {
        echo("wirejaws");
        printWireJaws();
    }
}
else if (part == "assembly")    assembly();
else if (part == "body")        printBody();
else if (part == "nut_left")    printNut(lefthand = true);
else if (part == "nut_right")   printNut(lefthand = false);
else if (part == "endcap_knob") printEndCap(knobside = true);
else if (part == "endcap_back") printEndCap(knobside = doubleKnob);
else if (part == "screw")       printScrew();
else if (part == "knob")        viseKnob();
else if (part == "wirejaws")    printWireJaws();
else assert(false, str("unknown part: ", part));

// =============================================================================
// Print orientation of each part
// =============================================================================

module printBody() {
    translate([0, 0, height/2])
        viseBody();
}

module printNut(lefthand = true) {
    translate([0, 0, 5])
        rotate([-90, 0, 0])
            viseNut(lefthand);
}

module printEndCap(knobside = true) {
    translate([0, 0, capThick/2])
        if (knobside)
            endCaps(hood = false, knobside = true);
        else
            rotate([0, 180, 0])
                endCaps(hood = false, knobside = false);
}

// The screw is cut in half along its length and both halves print flat side down.
module printScrew() {
    translate([-span - 1, 0, 0])
        intersection() {
            translate([0, 0, 200/2])
                cube([200, 200, 200], center = true);
            viseScrew();
        }

    rotate([0, 180, 0])
        translate([-span - 1, 0, 0])
            intersection() {
                translate([0, 0, -200/2])
                    cube([200, 200, 200], center = true);
                viseScrew();
            }
}

// The add-ons are 13 mm thick and centered on z, so lift them onto the bed.
module printWireJaws() {
    translate([ width/2 + 5, 170, 13/2]) wirejaws2();
    translate([-width/2 - 5, 170, 13/2]) wirejaws();
}

// With explode > 0 the screw lifts out of the body, the jaws lift above the
// screw and spread apart, and the end caps and knob move out along the screw.
module assembly() {
    printBody();

    translate([0, pitch*2 + explode/2, height/2 + explode*2])
        rotate([180, 0, 180])
            viseNut();

    translate([0, -pitch*2 - explode/2, height/2 + explode*2])
        rotate([180, 0, 0])
            viseNut(true);

    // far end: blind pocket faces in to hold the end of the screw,
    // or a through hole for the second knob
    translate([0, -length/2 - 5.1 - explode, height/2])
        rotate([-90, 0, 0])
            endCaps(hood = false, knobside = doubleKnob);

    // knob end: the screw's hex drive passes through to the knob
    translate([0, length/2 + 5.1 + explode, height/2])
        rotate([90, 180, 180])
            endCaps(hood = false, knobside = true);

    translate([0, 0, explode])
        rotate([0, 180, 0])
            translate([0, 0, -height/2])
                viseScrew();

    translate([0, length/2 + 20 + 11 + explode*2, height/2 + explode])
        rotate([0, 90, -90])
            viseKnob();

    if (doubleKnob)
        translate([0, -length/2 - 20 - 11 - explode*2, height/2 + explode])
            rotate([0, 90, 90])
                viseKnob();
}

// =============================================================================
// Vise parts
// =============================================================================

module viseBody() {
    difference() {
        union() {
            ccube([width, length, height], chamfer = chamfer, center = true);

            // mounting flange
            translate([0, 0, -height/2 + baseThick/2])
                ccube([width + baseWings, length, baseThick], chamfer = chamfer, center = true);
        }

        // end cap screw holes in the flange
        translate([0, 0, -height/2 + baseThick/2])
            rotate([90, 0, 0])
                holes(width = width + 10 + 3, height = 300, size = m3Hole);

        // mounting slots in the flange
        for (side = [-1, 1])
            translate([side * (width + baseWings/2)/2, 0, 0])
                hull()
                    holes(depth = length*0.6, size = 5);

        // dovetail slot for the jaws
        hWedge(l = length + 1, height = wHeight, ah = wAH, slop = slop);

        // end cap screw holes in the body
        rotate([90, 0, 0])
            bodyHoles(length = length + 20);
    }
}

// A jaw. One is left-hand and the other right-hand so they move in opposite directions.
module viseNut(lefthand = true) {
    difference() {
        union() {
            hWedge(l = 10, height = wHeight, ah = wAH, slop = 0);

            translate([0, 0, -height/2 - (4.999 - chamfer/2)])
                cube([wW2, 10, 10 - chamfer], center = true);

            // jaw face
            translate([0, -3/2, -height/2 - 5.1])
                ccube([width, 13, 10], chamfer = chamfer, center = true);

            // bump at the bottom of the nut so it doesn't twist when tightened
            translate([0, -3/2, height/2 - 4/2])
                cube([dia, 13, 4], center = true);
        }

        translate([0, -5 - 3, -height/2 - 5])
            rotate([90, 0, 0])
                viseGrips();

        // internal thread, a little oversized
        translate([0, -20/2, 0])
            rotate([90, 90, 0])
                acme_threaded_rod(d = dia + pitch/2, l = 40.01, left_handed = lefthand,
                                  pitch = pitch, starts = starts, $fn = 72,
                                  internal = true, bevel = true);
    }
}

// The drive screw: the overlap of a left-hand and a right-hand thread,
// with a hex drive on one end for the knob (both ends with doubleKnob).
// Along the screw axis (before the final rotate) the knob end is -z:
//   hex drive | collar | threads centered between the end caps | far end
module viseScrew() {
    threadLen = length - collarH*2;     // threads stop at the collar and the far cap

    rotate([90, 90, 0]) {
        intersection() {
            acme_threaded_rod(d = dia, l = threadLen, left_handed = true,
                              pitch = pitch, starts = starts, $fn = 72,
                              internal = false, bevel = false, blunt_start = true,
                              teardrop = false);
            acme_threaded_rod(d = dia, l = threadLen, left_handed = false,
                              pitch = pitch, starts = starts, $fn = 72,
                              internal = false, bevel = false, blunt_start = true,
                              teardrop = false);
        }

        // unthreaded core (root diameter) out to the end caps,
        // into the blind pocket on the far end when there is only one knob
        farEnd = doubleKnob ? length/2 : length/2 + 8;
        translate([0, 0, -length/2])
            cylinder(h = length/2 + farEnd, d = shaftdia, $fn = 72);

        // collar on the knob end, against the inside of the knob end cap
        translate([0, 0, -length/2 + collarH/2])
            cylinder(h = collarH, d = dia + pitch/2, center = true);

        // tapered hex drive for the knob
        hexDrive();
        if (doubleKnob)
            mirror([0, 0, 1])
                hexDrive();

        if (debug)
            %for (side = [-1, 1])
                translate([0, 0, side * (length/2 + 5)])
                    cylinder(h = 10, d = dia + pitch/2 + 5, center = true);
    }
}

module hexDrive() {
    translate([0, 0, -length/2 - 11])
        cylinder(h = 22, d2 = shaftdia, d1 = shaftdia - 0.5, $fn = 6, center = true);
}

module viseKnob() {
    kDia = height - 1;

    difference() {
        union() {
            ccylinder(h = 15, d = kDia, chamfer = 2, center = false);
            ccylinder(h = 20, d = dia + 4, center = false);
        }

        // tapered hex socket, pushes onto the screw
        translate([0, 0, 20/2 + 2])
            cylinder(h = 20, d2 = shaftdia, d1 = shaftdia - 0.5, $fn = 6, center = true);

        translate([0, 0, 15/2])
            rotate([90, 90, 0])
                cylinder(h = 99, d = m3Hole, center = true);

        grips(radius = (kDia + 1)/2, size = 2, span = 30);
    }
}

// hood = add a jaw-shaped hood with a grip pattern (not used by default)
// knobside = through hole for the screw; otherwise a blind hole
module endCaps(hood = true, knobside = true) {
    difference() {
        union() {
            ccube([width + baseWings, height, capThick], chamfer = chamfer, center = true);

            if (hood) {
                translate([0, -height/2 - 5.1, -3/2]) {
                    ccube([width, 10, 13], chamfer = chamfer, center = true);
                    translate([0, chamfer, 3/2])
                        cube([wW2, 10, 10], center = true);
                }
            }
        }

        // shallow recesses on the bottom edge
        for (i = [-width/2 : width/2 : width/2])
            translate([i, height/2 - 3/2, 0])
                rotate([90, 0, 0])
                    cylinder(h = 3.1, d = 6, center = true);

        // The screw hole is through on the knob side and a blind pocket on the
        // far side. Countersinks are on the outside face (-z for the knob cap,
        // +z for the far cap).
        if (knobside)
            translate([0, 0, -3])
                bodyHoles(throughHole = false, length = 16.1);
        else
            translate([0, 0, 3])
                bodyHoles(throughHole = true, length = 16.1);

        if (hood)
            translate([0, -height/2 - 5, -8])
                viseGrips();
    }
}

// Screw holes shared by the body and end caps, plus the hole for the drive screw.
module bodyHoles(throughHole = true, length) {
    // flange screws
    translate([0, height/2 - 5])
        holes(width = width + 10 + 3, size = m3Hole, height = length - 2.9, countersunk = 3);

    // body screws, one row if the straight section is too short for two
    span = (wAH - 4.5 < 6) ? 0.0001 : wAH - 4.5;
    holes(depth = span, width = iw + (width - iw)/2, size = m3Hole,
          height = length - 2.9, countersunk = 3);

    if (throughHole)
        cylinder(h = 13.1, d = shaftdia + 0.5, center = true);
    else
        translate([0, 0, 2])
            cylinder(h = 13, d = shaftdia + 0.5, center = true);
}

// The two wedges of the dovetail slide with the straight section between them.
module hWedge(l, height, ah, slop = 0) {
    sw = wW1;
    bw = wW2;

    translate([0, 0, -(height + ah)/2])
        wedge(w1 = sw + slop, w2 = bw + slop*2, h = height + slop, l = l, ah = ah, center = true);

    translate([0, 0, (height + ah)/2])
        wedge(w1 = bw + slop*2, w2 = sw + slop, h = height + slop, l = l, ah = ah, center = true);
}

// V grooves in a jaw face, plus the holes for an add-on jaw.
module viseGrips() {
    rotate([90, 0, 90])
        cylinder(h = width*2, d = 4, center = true, $fn = 4);

    rotate([0, 90, 90])
        cylinder(h = width*2, d = 4, center = true, $fn = 4);

    holes(width = 20, size = m3Hole, height = 20);
}

// =============================================================================
// Wire jaw add-ons (screw onto the jaw faces)
// =============================================================================

// Jaw with two slots for holding wires.
module wirejaws2() {
    shift = 15;

    difference() {
        wireJawBlank(shift);

        translate([10, -shift/2 - 6/2, 0])
            cube([14, 6.3, 99], center = true);

        translate([-10, -shift/2 - 6/2, 0])
            cube([16, 8.3, 99], center = true);

        translate([0, 0, 3.5])
            holes(width = 20, size = 3.2, countersunk = 3, height = 13 + 4.01);
    }
}

// Jaw with V notches for holding wires.
module wirejaws() {
    shift = 15;

    difference() {
        wireJawBlank(shift);

        translate([0, 0, 3.5])
            holes(width = 20, size = 3.2, countersunk = 3, height = 13 + 4.01);

        for (side = [-1, 1])
            translate([side*10, 0, 0])
                for (side = [-1, 1])
                    translate([side * 7.25/2, -10/2, 0])
                        spike(5, shift + 0.1, 13.1);
    }
}

// Block with V ridges that fit the grooves in the jaw face.
module wireJawBlank(shift) {
    translate([0, -shift/2, 0])
        ccube([width, 10 + shift, 13], chamfer = chamfer, center = true);

    translate([0, 0, 10/2 + 1.5]) {
        rotate([90, 0, 90])
            cylinder(h = width - chamfer, d = 4, center = true, $fn = 4);

        rotate([0, 90, 90])
            cylinder(h = 10, d = 4, center = true, $fn = 4);
    }
}

// Triangular prism used to cut the V notches.
module spike(w, h, t) {
    points = [[0, 0], [w/2, h], [-w/2, h], [0, 0]];

    translate([0, 0, -t/2])
        linear_extrude(t)
            rotate([180, 0])
                polygon(points);
}

// =============================================================================
// Helpers (from my ebox-ears-lid.scad library)
// =============================================================================

// holes - 1, 2 or 4 holes in a width x depth rectangle pattern
//   width only      -> 2 holes side by side
//   depth only      -> 2 holes front to back
//   width and depth -> 4 holes
//   neither         -> 1 hole at the center
module holes(width = 0, depth = 0, height = 100, size = 3.5, countersunk = 0,
             spin = 0, rotatehole = 0, fn = 60, taper = false, center = true) {
    rotate([0, 0, spin])
        for (x = (width) ? [-width/2, width/2] : [0])
            for (y = (depth) ? [-depth/2, depth/2] : [0])
                translate([x, y, 0]) {
                    rotate([0, 0, rotatehole])
                        if (!taper) cylinder(h = height, d = size, center = center, $fn = fn);
                        else        cylinder(h = height, d2 = size, d1 = size - taper, center = center, $fn = fn);

                    if (countersunk > 0 && taper)
                        translate([0, 0, -height/2])
                            cylinder(h = countersunk/2, d2 = size, d1 = size + countersunk, center = center, $fn = fn);

                    if (countersunk > 0 && !taper)
                        for (s = [-1, 1])
                            translate([0, 0, s * height/2])
                                cylinder(h = countersunk, d = size + countersunk, center = center, $fn = fn);
                }
}

// Cube with every edge chamfered at 45 degrees (always centered).
module ccube(x, center = true, chamfer = 1) {
    w = x[0];
    d = x[1];
    h = x[2];

    assert(w > chamfer*2);
    assert(d > chamfer*2);
    assert(h > chamfer*2);

    translate([-w/2, -d/2, -h/2])
        intersection() {
            linear_extrude(h)
                ccubeProfile([w, d], chamfer);

            rotate([0, 90, 0])
                translate([-h, 0, 0])
                    linear_extrude(w)
                        ccubeProfile([h, d], chamfer);

            rotate([90, 0, 0])
                translate([0, 0, -d])
                    linear_extrude(d)
                        ccubeProfile([w, h], chamfer);
        }
}

module ccubeProfile(size, chamfer) {
    if (chamfer)
        offset(delta = chamfer, chamfer = true) offset(r = -chamfer) square(size);
    else
        offset(r = chamfer) offset(r = -chamfer) square(size);
}

// Cylinder with 45 degree chamfers on the top and/or bottom edge.
module ccylinder(h, r, d, chamfer = 0.1, top = true, bottom = true, center = true) {
    radius = (r) ? r : d/2;

    difference() {
        cylinder(h = h, r = radius, center = center);

        if (bottom)
            translate([0, 0, center ? -h/2 : 0])
                rotate([0, 180, 0])
                    chamferRing(radius, chamfer);

        if (top)
            translate([0, 0, center ? h/2 : h])
                chamferRing(radius, chamfer);
    }
}

// Ring that cuts a 45 degree chamfer of size c on the edge of a cylinder of radius r.
module chamferRing(r, c) {
    if (r > 0 && c > 0)
        translate([0, 0, -c])
            rotate_extrude()
                translate([r - c, 0, 0])
                    difference() {
                        square(c + 0.1);
                        circle(c, $fn = 4);
                    }
}

// Trapezoid prism of length l along Y: w1 wide at the top, w2 at the bottom.
// ah adds a straight section of that height on the narrow side.
module wedge(w1, w2, h, l, ah = 0, center = false, flip = false) {
    points = [[0, h/2], [-w1/2, h/2], [-w2/2, -h/2], [w2/2, -h/2], [w1/2, h/2]];

    translate([0, center ? 0 : -l/2, center ? 0 : h/2])
        rotate([0, flip ? 180 : 0, 0]) {
            rotate([90, 0, 0])
                linear_extrude(height = l, center = true)
                    polygon(points);

            if (ah)
                translate([0, 0, (w1 > w2) ? -ah/2 - h/2 + 0.001 : ah/2 + h/2 - 0.001])
                    cube([min(w1, w2), l, ah], center = true);
        }
}

// Round pegs spaced `span` degrees apart on a circle of `radius`, for knurling a knob.
module grips(size = 1, radius = 120, height = 200, span = 7.5, skip = 0, fn = 16, slant = 0,
             twist = 0, taper = 0, scale = [1, 1, 1], range = 360, center = true) {
    for (a = [0 + skip : span : range + skip])
        translate([sin(a)*radius, cos(a)*radius, 0])
            if (twist || slant || scale)
                rotate([0, slant, 180 - a - twist])
                    scale(scale)
                        cylinder(h = height, r1 = size, r2 = size - taper, center = center, $fn = fn);
            else
                cylinder(h = height, r1 = size, r2 = size - taper, center = center, $fn = fn);
}
