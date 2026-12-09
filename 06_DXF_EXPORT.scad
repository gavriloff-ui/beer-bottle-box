// OpenSCAD скрипт для пакетного экспорта деталей в DXF для ЧПУ
// Ящик БЕЗ КРЫШКИ — 5 деталей. Геометрия ИДЕНТИЧНА 03_MODEL.scad.
//
// Использование:
//   openscad.com -o dxf/01_bottom.dxf -D "export_part=1" 06_DXF_EXPORT.scad

// ============================================================
// ПАРАМЕТРЫ (те же, что в 03_MODEL.scad)
// ============================================================

bottle_d = 93;
bottle_h = 265;
neck_d = 27;
cols = 2;
rows = 3;
ply = 9;
ply_gap = 0.2;
sw = ply + ply_gap;
minifix_d = 15;
minifix_depth = 12;
minifix_from_edge = 18;
dowel_d = 8;
dowel_depth = 20;
groove_d = 4;
vent_d_wall = 12;
vent_d_bottom = 10;
lap_gap = 0.1;
eps_z = 0.5;

// ============================================================
// ВЫЧИСЛЯЕМЫЕ
// ============================================================

pitch = bottle_d + 3;
margin = 10;
inner_w = cols * pitch + 2*margin;
inner_l = rows * pitch + 2*margin;
inner_h = bottle_h + 15;
outer_w = inner_w + 2*ply;
outer_l = inner_l + 2*ply;
wall_h = inner_h + groove_d;
outer_h = ply - groove_d + wall_h;

div_h = inner_h - ply;
long_div_l = inner_l + 2*groove_d;
cross_div_w = inner_w + 2*groove_d;
div_x0 = ply - groove_d;
div_y0 = ply - groove_d;

cell_x = [for (r = [0:rows-1]) ply + margin + r*pitch + pitch/2];
cell_y = [for (c = [0:cols-1]) ply + margin + c*pitch + pitch/2];
cross_t = [for (r = [1:rows-1]) ply + margin + r*pitch - ply/2];
long_y = outer_w/2 - ply/2;

hole_d = bottle_d + 4;
hole_z = div_h - hole_d/2 - 12;
hole_x = [for (x = cell_x) x - div_x0];
hole_y = [for (y = cell_y) y - div_y0];
slot_x = [for (cx = cross_t) cx - div_x0];
slot_y = long_y - div_y0;

dx = [ply + minifix_from_edge,
      ply + minifix_from_edge + 58,
      outer_l - ply - minifix_from_edge - 58,
      outer_l - ply - minifix_from_edge];
dy = [ply + inner_w/4, ply + 3*inner_w/4];

cam_depth = min(minifix_depth, ply);
minifix_ok = (ply >= minifix_depth) && (ply/2 >= minifix_d/2) && (ply >= dowel_d + 2);

// ============================================================
// МОДУЛИ ДЕТАЛЕЙ
// ============================================================

module dowel_hole(pos_x, pos_y) {
    translate([pos_x, pos_y, -0.1])
        cylinder(d=dowel_d, h=dowel_depth + 0.1, $fn=24);
}

module cam_hole(pos_x, pos_y) {
    translate([pos_x, pos_y, ply - cam_depth])
        cylinder(d=minifix_d, h=cam_depth + 0.1, $fn=24);
}

module vent_hole(pos_x, pos_y, d=vent_d_bottom) {
    translate([pos_x, pos_y, -0.1])
        cylinder(d=d, h=ply + 0.2, $fn=24);
}

// 1. ДНО — 326 × 230 × 9, пазы по периметру сверху (глубина 4)
module bottom_part() {
    difference() {
        cube([outer_l, outer_w, ply]);
        translate([-0.1, 0, ply - groove_d])
            cube([outer_l + 0.2, ply, groove_d + 0.1]);
        translate([-0.1, outer_w - ply, ply - groove_d])
            cube([outer_l + 0.2, ply, groove_d + 0.1]);
        translate([0, ply - 0.1, ply - groove_d])
            cube([ply, inner_w + 0.2, groove_d + 0.1]);
        translate([outer_l - ply, ply - 0.1, ply - groove_d])
            cube([ply, inner_w + 0.2, groove_d + 0.1]);

        if (minifix_ok) for (x = dx) {
            cam_hole(x, ply/2);
            cam_hole(x, outer_w - ply/2);
        }
        if (minifix_ok) for (y = dy) {
            cam_hole(ply/2, y);
            cam_hole(outer_l - ply/2, y);
        }

        for (x = cell_x, y = cell_y) vent_hole(x, y);
    }
}

// 2. ДЛИННАЯ СТЕНКА — 326 × 284 × 9
//    ВЕРТИКАЛЬНЫЕ пазы под поперечные перегородки (глубина 4+0.1 с Y=9)
module long_wall() {
    difference() {
        cube([outer_l, ply, wall_h]);
        for (cx = cross_t)
            translate([cx - ply_gap/2, ply - groove_d - lap_gap, groove_d - lap_gap])
                cube([sw, groove_d + lap_gap + 0.1, div_h + 2*lap_gap]);
        if (minifix_ok) for (x = dx) dowel_hole(x, ply/2);
        for (z = [50 - (ply - groove_d), 150 - (ply - groove_d)],
             x = [cell_x[0], cell_x[1], cell_x[2]])
            translate([x, -0.1, z])
                rotate([-90, 0, 0])
                    cylinder(d=vent_d_wall, h=ply + 0.2, $fn=24);
    }
}

// 3. КОРОТКАЯ СТЕНКА — 212 × 284 × 9
//    ВЕРТИКАЛЬНЫЙ паз под продольную перегородку (глубина 4+0.1 с X=9)
module short_wall() {
    difference() {
        cube([ply, inner_w, wall_h]);
        translate([ply - groove_d - lap_gap, long_y - ply - ply_gap/2, groove_d - lap_gap])
            cube([groove_d + lap_gap + 0.1, sw, div_h + 2*lap_gap]);
        if (minifix_ok) for (y = dy) dowel_hole(ply/2, y - ply);
        for (z = [50 - (ply - groove_d), 150 - (ply - groove_d)], y = dy)
            translate([-0.1, y - ply, z])
                rotate([0, 90, 0])
                    cylinder(d=vent_d_wall, h=ply + 0.2, $fn=24);
    }
}

// 4. ПРОДОЛЬНАЯ ПЕРЕГОРОДКА — 316 × 9 × 271
//    Полупазы СВЕРХУ до середины минус зазор
module long_divider() {
    difference() {
        cube([long_div_l, ply, div_h]);
        for (x = hole_x)
            translate([x, -0.1, hole_z])
                rotate([-90, 0, 0])
                    cylinder(d=hole_d, h=ply + 0.2, $fn=48);
        for (sx = slot_x)
            translate([sx - ply_gap/2, -0.5, div_h/2 - lap_gap/2])
                cube([sw, ply + 1, div_h/2 + eps_z]);
    }
}

// 5. ПОПЕРЕЧНАЯ ПЕРЕГОРОДКА — 9 × 220 × 271
//    Полупаз СНИЗУ до середины плюс зазор
module cross_divider() {
    difference() {
        cube([ply, cross_div_w, div_h]);
        for (y = hole_y)
            translate([-0.1, y, hole_z])
                rotate([0, 90, 0])
                    cylinder(d=hole_d, h=ply + 0.2, $fn=48);
        translate([-0.5, slot_y - ply_gap/2, -eps_z])
            cube([ply + 1, sw, div_h/2 + lap_gap/2 + eps_z]);
    }
}

// ============================================================
// ЭКСПОРТ DXF (раскомментируйте нужную строку)
// Перед projection деталь РАЗВЁРЫВАЕТСЯ в плоскость XY —
// иначе вид сверху даёт не ту грань.
// ============================================================

// projection(cut=false) bottom_part();                                  // 1. Дно        326 × 230
// projection(cut=false) rotate([-90,0,0]) long_wall();                  // 2. Длинная     326 × 284
// projection(cut=false) rotate([0,90,0]) short_wall();                  // 3. Короткая    284 × 212
// projection(cut=false) rotate([-90,0,0]) long_divider();               // 4. Продольная  316 × 271
// projection(cut=false) rotate([0,90,0]) cross_divider();               // 5. Поперечная  271 × 220

// ============================================================
// ПАКЕТНЫЙ ЭКСПОРТ ЧЕРЕЗ COMMAND LINE
// ============================================================
/*
openscad.com -o "dxf/01_bottom.dxf"        -D "PART=1" 06_DXF_EXPORT.scad
openscad.com -o "dxf/02_long_wall.dxf"     -D "PART=2" 06_DXF_EXPORT.scad
openscad.com -o "dxf/03_short_wall.dxf"    -D "PART=3" 06_DXF_EXPORT.scad
openscad.com -o "dxf/04_long_divider.dxf"  -D "PART=4" 06_DXF_EXPORT.scad
openscad.com -o "dxf/05_cross_divider.dxf" -D "PART=5" 06_DXF_EXPORT.scad
*/

// Номер детали задаётся снаружи: -D "PART=N"
PART = undef;

if (PART == 1) projection(cut=false) bottom_part();
if (PART == 2) projection(cut=false) rotate([-90,0,0]) long_wall();
if (PART == 3) projection(cut=false) rotate([0,90,0]) short_wall();
if (PART == 4) projection(cut=false) rotate([-90,0,0]) long_divider();
if (PART == 5) projection(cut=false) rotate([0,90,0]) cross_divider();

// ============================================================
// ИНФОРМАЦИЯ В КОНСОЛИ
// ============================================================

echo("=== DXF EXPORT (без крышки, 5 деталей) ===");
echo("1 Bottom      :", outer_l, "x", outer_w);
echo("2 LongWall    :", outer_l, "x", wall_h);
echo("3 ShortWall   :", inner_w, "x", wall_h);
echo("4 LongDivider :", long_div_l, "x", div_h);
echo("5 CrossDivider:", cross_div_w, "x", div_h);
echo("Minifix holes :", minifix_ok ? "YES" : "NO (фурнитура не помещается в 9 мм)");
echo("Kerf: внутр. контуры +0.2 на радиус; пазы ширина", sw);
