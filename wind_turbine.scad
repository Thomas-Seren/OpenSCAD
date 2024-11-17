outer_diameter=60;
hub_thickness=7;
hub_Di=2.5;
hub_Da=11;
blade_thickness=0.8;
blade_aspect_ratio=2.5;
blade_angle=-40;
blade_number=5;
blade_length = outer_diameter/2-2;
blade_offset = outer_diameter/2 - blade_length/2;
straight_width=3;
part=0; // [0:hub,1:blade,2:turbine, 3:double_blade]
$fn=72; // [72,360]
module blade(extra_thickness=0){
    difference() {
        translate([blade_offset,0,0])
        scale([blade_length+extra_thickness,blade_length/blade_aspect_ratio+extra_thickness])
        cylinder(h=blade_thickness+extra_thickness,d=1,center=true);
        cube([straight_width*2-extra_thickness,20,20],center=true);
        // translate([straight_width,0,0])
        // cylinder(h=10,d=2,center=true);
    };
}
module rotated_blade(extra_thickness=.1){
    rotate([blade_angle,0,0])blade(extra_thickness=extra_thickness);
}
module hub(){
    difference(){
        cylinder(h=hub_thickness,d=hub_Da,center=true);
        cylinder(h=hub_thickness*2,d=hub_Di,center=true);
        for (n=[1:blade_number]){
            rotate([0,0,n*360/blade_number]){
                rotated_blade();
            }
        }
    };
}
if (part==0){
    hub();
}


if (part==1){
    blade();
} 
if (part==2){
    color([.9,.6,0]){
        hub();
        for (n=[1:blade_number]){
            rotate([0,0,n*360/blade_number])rotated_blade(0);
        }
    }
}
if (part == 3) {
    union(){
        translate([blade_length/2,blade_length/2*(1+1/blade_aspect_ratio),0]){
            rotate([0,0,90])translate([-blade_length/2,0,0])blade();}
        blade();
    }
}