// OpenSCAD скрипт для пакетного экспорта деталей в DXF для ЧПУ
// Ящик БЕЗ КРЫШКИ — 5 деталей
//
// Использование:
//   openscad.com -o dxf/01_bottom.dxf -D "export_part=1" 06_DXF_EXPORT.scad
//   openscad.com -o dxf/02_long_wall.dxf -D "export_part=2" 06_DXF_EXPORT.scad
//   ... и т.д.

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
minifix_d = 15;
minifix_depth = 12;
minifix_from_edge = 18;
groove_w = ply;
groove_d = 4;
vent_d_wall = 12;
vent_d_bottom = 10;

// ============================================================
// ВЫЧИСЛЯЕМЫЕ
// ============================================================

pitch = bottle_d + 3;
inner_w = cols * pitch + 20;
inner_l = rows * pitch + 20;
inner_h = bottle_h + 15;
outer_w = inner_w + 2*ply;
outer_l = inner_l + 2*ply;
outer_h = inner_h + ply;
long_part_h = inner_h - ply;
long_part_l = inner_l;
cross_part_h = inner_h - ply;
cross_part_w = inner_w;

// ============================================================
// МОДУЛИ ДЕТАЛЕЙ (копия из 03_MODEL.scad)
// ============================================================

module dowel_hole(pos_x, pos_y) {
    translate([pos_x, pos_y, 0])
        cylinder(d=8, h=ply, $fn=24);
}

module vent_hole(pos_x, pos_y, d=vent_d_wall, h=ply) {
    translate([pos_x, pos_y, 0])
        cylinder(d=d, h=h, $fn=24);
}

module minifix_socket(pos_x, pos_y, flip=false) {
    translate([pos_x, pos_y, flip ? 0 : ply - minifix_depth])
        cylinder(d=minifix_d, h=minifix_depth, $fn=24);
}

// 1. ДНО
module bottom_part() {
    difference() {
        translate([-ply/2, -ply/2, 0])
            cube([outer_l, outer_w, ply]);
        
        // Пазы под стенки
        translate([ply - groove_d, ply, 0])
            cube([inner_l, groove_w, ply]);
        translate([ply - groove_d, ply + inner_w + groove_w, 0])
            cube([inner_l, groove_w, ply]);
        translate([ply, ply - groove_d, 0])
            cube([groove_w, inner_w, ply]);
        translate([ply + inner_l + groove_w, ply - groove_d, 0])
            cube([groove_w, inner_w, ply]);
        
        // Дюбели для длинных стенок (8 шт.)
        for (i = [0:1], j = [0:3]) {
            x = ply + groove_w + minifix_from_edge + j * (inner_l - 2*minifix_from_edge) / 3;
            y = i * (inner_w + 2*groove_w + ply);
            dowel_hole(x, y);
        }
        // Дюбели для коротких стенок (4 шт.)
        for (i = [0:1], j = [0:1]) {
            x = i * (inner_l + 2*groove_w + ply);
            y = ply + groove_w + minifix_from_edge + j * (inner_w - 2*minifix_from_edge);
            dowel_hole(x, y);
        }
        
        // Вентиляция дна (6 отверстий)
        for (c = [0:cols-1], r = [0:rows-1]) {
            vx = ply + 10 + c * pitch + pitch/2;
            vy = ply + 10 + r * pitch + pitch/2;
            vent_hole(vx, vy, vent_d_bottom, ply);
        }
    }
}

// 2. ДЛИННАЯ СТЕНКА
module long_wall() {
    difference() {
        translate([-ply/2, 0, 0])
            cube([outer_l, ply, inner_h]);
        
        // Паз под продольную перегородку
        pg_y = (inner_h - cross_part_h) / 2;
        translate([ply - groove_d, -ply/2, ply + pg_y])
            cube([inner_l, ply, groove_d]);
        
        // Втулки Minifix для дна (4 шт.)
        for (j = [0:3]) {
            x = ply + groove_w + minifix_from_edge + j * (inner_l - 2*minifix_from_edge) / 3;
            minifix_socket(x, ply/2, false);
        }
        
        // Вентиляция: 6 отверстий
        for (r = [0:1], c = [0:2]) {
            vx = ply + groove_w + 30 + c * 80;
            vy = ply/2;
            vz = 50 + r * 100;
            translate([vx, vy, vz])
                cylinder(d=vent_d_wall, h=ply, $fn=24);
        }
    }
}

// 3. КОРОТКАЯ СТЕНКА
module short_wall() {
    difference() {
        translate([0, -ply/2, 0])
            cube([ply, outer_w, inner_h]);
        
        // Паз под поперечные перегородки
        pg_y = (inner_h - cross_part_h) / 2;
        translate([-ply/2, ply - groove_d, ply + pg_y])
            cube([ply, inner_w, groove_d]);
        
        // Втулки Minifix для дна (2 шт.)
        for (j = [0:1]) {
            y = ply + groove_w + minifix_from_edge + j * (inner_w - 2*minifix_from_edge);
            minifix_socket(ply/2, y, false);
        }
        
        // Вентиляция: 4 отверстия
        for (r = [0:1], c = [0:1]) {
            vx = ply/2;
            vy = ply + groove_w + 30 + c * 60;
            vz = 50 + r * 100;
            translate([vx, vy, vz])
                cylinder(d=vent_d_wall, h=ply, $fn=24);
        }
    }
}

// 4. ПРОДОЛЬНАЯ ПЕРЕГОРОДКА
module long_divider() {
    difference() {
        translate([0, 0, 0])
            cube([long_part_l, ply, long_part_h]);
        
        // Отверстия под бутылки (3 шт.)
        hole_d = bottle_d + 4;
        hz = long_part_h - (hole_d/2) - 12;
        for (r = [0:rows-1]) {
            hx = 10 + r * pitch + pitch/2;
            hy = ply/2;
            translate([hx, hy, hz])
                cylinder(d=hole_d, h=ply + 2, $fn=48);
        }
        
        // Пазы под поперечные перегородки (2 шт.)
        for (c = [0:1]) {
            cx = 10 + (c+0.5) * pitch + pitch/2 - ply/2;
            translate([cx, -ply/2, 0])
                cube([ply, ply + 2, long_part_h]);
        }
    }
}

// 5. ПОПЕРЕЧНАЯ ПЕРЕГОРОДКА
module cross_divider() {
    difference() {
        translate([0, 0, 0])
            cube([ply, cross_part_w, cross_part_h]);
        
        // Отверстия под бутылки (2 шт.)
        hole_d = bottle_d + 4;
        hz = cross_part_h - (hole_d/2) - 12;
        for (c = [0:cols-1]) {
            hx = ply/2;
            hy = 10 + c * pitch + pitch/2;
            translate([hx, hy, hz])
                cylinder(d=hole_d, h=ply + 2, $fn=48);
        }
        
        // Паз под продольную перегородку (в центре)
        translate([-ply/2, cross_part_w/2 - ply/2, 0])
            cube([ply*2, ply, cross_part_h]);
    }
}

// ============================================================
// ЭКСПОРТ DXF (раскомментируйте нужную строку)
// ============================================================

// projection(cut=false) bottom_part();     // 1. Дно
// projection(cut=false) long_wall();       // 2. Длинная стенка (×2)
// projection(cut=false) short_wall();      // 3. Короткая стенка (×2)
// projection(cut=false) long_divider();    // 4. Продольная перегородка (×1)
// projection(cut=false) cross_divider();   // 5. Поперечная перегородка (×2)

// ============================================================
// ПАКЕТНЫЙ ЭКСПОРТ ЧЕРЕЗ COMMAND LINE
// ============================================================
/*
# Windows PowerShell / CMD — по одной команде на деталь:

openscad.com -o "dxf/01_bottom.dxf"        -D "export_part=1" 06_DXF_EXPORT.scad
openscad.com -o "dxf/02_long_wall.dxf"     -D "export_part=2" 06_DXF_EXPORT.scad
openscad.com -o "dxf/03_short_wall.dxf"    -D "export_part=3" 06_DXF_EXPORT.scad
openscad.com -o "dxf/04_long_divider.dxf"  -D "export_part=4" 06_DXF_EXPORT.scad
openscad.com -o "dxf/05_cross_divider.dxf" -D "export_part=5" 06_DXF_EXPORT.scad
*/

// Условный рендер для CLI (если передан export_part)
PART = undef;
if (defined("export_part")) PART = export_part;

if (PART == 1) projection(cut=false) bottom_part();
if (PART == 2) projection(cut=false) long_wall();
if (PART == 3) projection(cut=false) short_wall();
if (PART == 4) projection(cut=false) long_divider();
if (PART == 5) projection(cut=false) cross_divider();

// ============================================================
// ИНФОРМАЦИЯ В КОНСОЛИ
// ============================================================

echo("=== DXF EXPORT READY (без крышки, 5 деталей) ===");
echo("Parts: 1=Bottom, 2=LongWall, 3=ShortWall, 4=LongDiv, 5=CrossDiv");
echo("Usage: openscad -o file.dxf -D 'export_part=N' 06_DXF_EXPORT.scad");
echo("Sheet 1525x1525: 3 boxes per sheet | Sheet 2440x1220: 4 boxes per sheet");
echo("Ply: ", ply, "mm | Bottle: ", bottle_d, "x", bottle_h, "mm");
echo("Kerf compensation: add ", ply_gap, "mm to all internal corners");
