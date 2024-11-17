display = 1; // [1: Assembly, 2: Hook, 3: Joiner, 4: Printing]
hole_diameter = 6;
hole_distance = 200;
extra_width = 7.5;
joiner_height = 15;
hook_thickness = 8;
hook_width = 5;
n_hooks = 4;
opening_angle=10;
hook_angle=90;
hook_lower_length=25;
hook_finger_length=15;
hook_finger_diameter=5;

print_offset = 5;

offset = 0.2;
$fn = 20;

joiner_width = extra_width * 2 + hole_diameter;
inner_width = joiner_width + 2 * offset;
inner_height = joiner_height + 2 * offset;
hook_outer_width = inner_width + 2 * hook_width;
hook_outer_height = inner_height + 2 * hook_width;
module joiner_half(){
    translate([0, -hole_distance/2, 0]){
        difference() {
            union(){
                translate([0, hole_distance/4, 0]){
                    cube(size = [2*extra_width + hole_diameter, hole_distance/2, joiner_height], center=true);
                };
                cylinder(h = joiner_height, r = extra_width + hole_diameter/2, center=true);
            };
            cylinder(h = joiner_height*2, r = hole_diameter/2, center=true);
        };
    };
};

module joiner(){
    union(){
        joiner_half();
        mirror([0,1,0]){
            joiner_half();
        }
    };
}
module hook() {
        difference() {
            union() {
                hook_body();
                translate(v = [0,-inner_height/2-hook_width,0])
                {
                    hook_finger();
                };
            };
            hook_cutout();
        };
};
module hook_cutout() {
    cube(size=[inner_width, inner_height, 2*hook_thickness], center=true);
};
module hook_body() {
        union(){
            for (x = [-1, 1]){
                for (y = [-1,1]){
                    translate(v = [x*inner_width/2, y*inner_height/2]){
                        cylinder(h=hook_thickness, r=hook_width, center=true);
                    };
                };
            };
            cube(size=[inner_width, joiner_height + 2*offset + 2*hook_width, hook_thickness], center=true);
            cube(size=[inner_width + 2*hook_width, joiner_height + 2*offset, hook_thickness], center=true);
        };
}

module finger(
    P0, P1, r0, r1, t
){
    dx = P1[0]-P0[0];
    dy = P1[1]-P0[1];
    l = (dx ^ 2 + dy ^ 2) ^ .5;
    angle = atan2(dy, dx);
    echo(angle);
    w = min(r0, r1) * 2;
    opening_angle = asin((r1-r0) / l);
    echo(opening_angle*2);
    P0l = P0 + r0 * [sin(angle - opening_angle), -cos(angle - opening_angle)];
    P0u = P0 - r0 * [sin(angle + opening_angle), -cos(angle + opening_angle)];
    P1l = P1 + r1 * [sin(angle - opening_angle), -cos(angle - opening_angle)];
    P1u = P1 - r1 * [sin(angle + opening_angle), -cos(angle + opening_angle)];
    union(){
        translate(v = P0){cylinder(t,r=r0,center=true);} 
        translate(v = P1){cylinder(t,r=r1,center=true);}
        positioned_cube(P0 = P0l, P1 = P1l, w = w, t = t);
        positioned_cube(P0 = P0u, P1 = P1u, w = -w, t = t);
    }

}
module hook_finger(){
    elbow_position = hook_lower_length*[cos(opening_angle/2), sin(-opening_angle/2)];
    elbow_diameter = hook_finger_diameter + sin(opening_angle/2) * hook_finger_length * 2 ;
    tip_position = elbow_position + hook_finger_length * [cos(hook_angle),  sin(hook_angle)];
    start_diameter = elbow_diameter + sin(opening_angle/2) * hook_lower_length * 2;
    lower_tip_position = tip_position + hook_finger_diameter / 2 * [sin(hook_angle + opening_angle/2), - cos(hook_angle + opening_angle/2)];
    upper_tip_position = tip_position - hook_finger_diameter / 2 * [sin(hook_angle - opening_angle/2), - cos(hook_angle - opening_angle/2)];
    echo(tip_position);
    echo(lower_tip_position);
    translate(v = [0, start_diameter/2]){ 
        union(){
            finger(elbow_position, tip_position, elbow_diameter/2, hook_finger_diameter/2, hook_thickness);
            finger([0,0], elbow_position, start_diameter / 2, elbow_diameter/2, hook_thickness);
        };
    };
}
module positioned_cube(P0, P1, w, t) {
    dx = P1[0]-P0[0];
    dy = P1[1]-P0[1];
    l = (dx ^ 2 + dy ^ 2) ^ .5;
    angle = atan2(dy, dx);
    echo(angle);
    center = [(P0[0] + P1[0]) / 2 - sin(angle) * w/2,  (P0[1] + P1[1]) / 2 + cos(angle) * w/2];
    translate(v = center){
        rotate([0,0,angle]){
            cube([l, abs(w), t], center=true);
        } 
    } 
  
}
if (display == 1){
joiner();
for (ii = [1:n_hooks])
    translate([0, (ii) * hole_distance/(n_hooks+1) - hole_distance/2, 0]){
        
        rotate([90,0,0]){
        
            hook(); 
        };
    };
}
else if(display == 3){
    joiner();
}
else if(display == 2){
    hook();
}
else if(display == 4){
    $fn = 300;
    union()
    translate(v = [joiner_width/2, (hole_diameter+hole_distance)/2+extra_width, joiner_height/2]) {
        joiner();	
    };
    for (ii = [1:n_hooks]){
        translate(v = [joiner_width + hook_outer_width/2 + print_offset, hook_outer_height/2 + (ii-1) * (hook_outer_height + print_offset), hook_thickness/2 ]){
            hook();

        } 
    }
}
// hook_finger();
// positioned_cube(P0 = [0,0], P1 = [10,20], w = 5, t = 10);
// positioned_cube(P0 = [10,20], P1 = [20,0], w = -5, t = 10);