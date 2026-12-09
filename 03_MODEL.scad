// ================================================================
// Ящик для бутылок с бугельной пробкой — v3.0
// Открытый верх · КРЕПЁЖ ШИП-ПАЗ (без фурнитуры)
// Фанера 6 мм (корпус) + 3 мм (перегородки)
// Сотовая (гексагональная) вентиляция · ручки на коротких стенках
// Брендинг: гексагональный медальон на длинной стенке
//
// Рендеринг: F5 предпросмотр, F6 рендер
// ================================================================

// ---------- БУТЫЛКА И РАСКЛАДКА ----------
bottle_d = 93;
bottle_h = 265;
cols = 2;  rows = 3;
pitch  = 104;
margin = 10;

// ---------- МАТЕРИАЛ ----------
wall_ply = 6;
div_ply  = 3;
ply_gap  = 0.2;

// ---------- ШИП-ПАЗ ----------
tenon_h  = 3;     // шип по нижнему торцу стенки (в паз дна)
corner_h = 42;    // высота углового шипа
corner_l = 6;     // длина углового шипа = толщина стенки (проушный)

// ---------- РУЧКА (короткая стенка) ----------
handle_len = 80;
handle_h   = 30;
handle_z   = 140;

// ---------- СОТЫ ----------
hex_flat = 46;
hex_web  = 7;
hex_cell = 96;    // ячейка под бутылку в перегородках

// ---------- БРЕНДИНГ ----------
med_flat  = 62;
med_depth = 2;
med_x     = 172;
med_z     = 215;

// ================================================================
// РАЗМЕРЫ
// ================================================================
inner_l = rows*pitch + 2*margin;            // 332
inner_w = cols*pitch + 2*margin;            // 228
inner_h = bottle_h + 15;                    // 280

wall_l = inner_l + 2*wall_ply;              // 344
wall_w = inner_w + 2*wall_ply;              // 240
bottom_l = wall_l;                          // 344 — БЕЗ выноса (встык)
bottom_w = wall_w;                          // 240

wall_h  = inner_h + tenon_h;                // 283
outer_h = wall_ply + inner_h;               // 286

cell_x  = [for (r=[0:rows-1]) wall_ply + margin + r*pitch + pitch/2];
cell_y  = [for (c=[0:cols-1]) wall_ply + margin + c*pitch + pitch/2];
bound_x = [for (r=[1:rows-1]) wall_ply + margin + r*pitch];
cross_x = [for (b=bound_x) b - div_ply/2];   // 130.5, 234.5
long_y  = wall_w/2 - div_ply/2;             // 118.5

groove_ins   = div_ply + ply_gap;           // 3.2 — заход перегородки в паз
long_div_l   = inner_l;                     // 332
cross_div_l  = inner_w + 2*groove_ins;      // 234.4
cross_div_y0 = wall_ply - groove_ins;       // 2.8
long_div_x0  = wall_ply;                    // 6

hex_z = inner_h - hex_cell/2 - 22;          // 171

echo("=== ЯЩИК v3.0 · ШИП-ПАЗ · 6/3 мм · СОТЫ ===");
echo("ГАБАРИТ:", bottom_l, "x", bottom_w, "x", outer_h);
echo("СВЕТ:", inner_l, "x", inner_w, "x", inner_h);
echo("ДНО:", bottom_l, "x", bottom_w, "x", wall_ply, "(без выноса — встык)");
echo("СТЕНКА ДЛИННАЯ:", wall_l, "x", wall_h, "x", wall_ply);
echo("СТЕНКА КОРОТКАЯ:", inner_w, "x", wall_h, "x", wall_ply);
echo("ПЕРЕГОРОДКИ", div_ply, "мм: продольная", long_div_l, "x", inner_h,
     ", поперечная", cross_div_l, "x", inner_h, "(2 шт.)");
echo("КРЕПЁЖ: шип-паз, БЕЗ фурнитуры");
echo("СОТЫ: гексагон", hex_flat, "мм, перемычка", hex_web, "мм");
echo("ЯЧЕЙКИ ПОД БУТЫЛКУ: гексагон", hex_cell, "мм");
echo("РУЧКА:", handle_len, "x", handle_h, "в КОРОТКОЙ стенке");
echo("МЕДАЛЬОН: гексагон", med_flat, "мм, выборка", med_depth, "мм");

// ================================================================
// ГЕКСАГОНАЛЬНЫЕ ПРИМИТИВЫ
// ================================================================
module hexagon2d(flat) {
    R = flat / sqrt(3);
    polygon([for (i=[0:5]) [R*cos(60*i), R*sin(60*i)]]);
}

module honeycomb2d(w, h, flat, web) {
    sx = flat + web;
    sy = (flat/sqrt(3)*2) + web;
    nx = floor(w/sx);
    ny = floor(h/sy);
    hx = flat/sqrt(3);
    hy = flat/2;
    for (j=[0:ny], i=[0:nx]) {
        ox = hx + i*sx + (j % 2 == 1 ? sx/2 : 0);
        oy = hy + j*sy;
        if (ox + hx <= w && oy + hy <= h) translate([ox, oy]) hexagon2d(flat);
    }
}

// Сотовый вырез сквозь деталь вдоль Y (поле: X=ширина, Y=высота по Z)
module honeycomb_y(w, h, flat, web, thick) {
    translate([0, thick + 0.1, 0]) rotate([90,0,0])
        linear_extrude(thick + 0.2) honeycomb2d(w, h, flat, web);
}
// Сотовый вырез сквозь деталь вдоль X (поле: X=высота по Z, Y=ширина)
module honeycomb_x(w, h, flat, web, thick) {
    translate([thick + 0.1, 0, 0]) rotate([0,-90,0])
        linear_extrude(thick + 0.2) honeycomb2d(w, h, flat, web);
}
module honeycomb_z(w, h, flat, web, thick) {
    translate([0, 0, -0.1]) linear_extrude(thick + 0.2) honeycomb2d(w, h, flat, web);
}

// ================================================================
// 1. ДНО — 344 x 240 x 6
// ================================================================
module bottom_part() {
    difference() {
        cube([bottom_l, bottom_w, wall_ply]);

        // Пазы под шипы стенок (по линиям стенок)
        translate([-0.1, -0.1, wall_ply - tenon_h])
            cube([bottom_l + 0.2, wall_ply + 0.1, tenon_h + 0.1]);
        translate([-0.1, wall_w - wall_ply, wall_ply - tenon_h])
            cube([bottom_l + 0.2, wall_ply + 0.1, tenon_h + 0.1]);
        translate([-0.1, wall_ply - 0.1, wall_ply - tenon_h])
            cube([wall_ply + 0.1, inner_w + 0.2, tenon_h + 0.1]);
        translate([wall_l - wall_ply, wall_ply - 0.1, wall_ply - tenon_h])
            cube([wall_ply + 0.1, inner_w + 0.2, tenon_h + 0.1]);

        // Сотовая вентиляция
        translate([wall_ply + 8, wall_ply + 8, 0])
            honeycomb_z(inner_l - 16, inner_w - 16, hex_flat, hex_web, wall_ply);
    }
}

// ================================================================
// 2. СТЕНКА ДЛИННАЯ — 344 x 283 x 6
//    Локально: X 0..wall_l, Y 0..wall_ply, Z 0..wall_h
//    Нижние 3 мм (Z 0..tenon_h) — ШИП в паз дна
// ================================================================
module long_wall() {
    difference() {
        cube([wall_l, wall_ply, wall_h]);

        // Проушные гнёзда в торцах (вертикальные, открыты сверху)
        for (i=[0:1]) {
            x0 = i * (wall_l - corner_l);
            translate([x0 - 0.1, -0.1, tenon_h])
                cube([corner_l + 0.2, wall_ply + 0.2, corner_h + 0.1]);
        }

        // Пазы под поперечные перегородки (с внутренней грани Y=6)
        for (cx = cross_x)
            translate([cx, wall_ply - groove_ins, tenon_h])
                cube([div_ply + 2*ply_gap, groove_ins + 0.1, wall_h - tenon_h + 0.1]);

        // Сотовая вентиляция — 2 поля МЕЖДУ пазами перегородок
        translate([22, -0.1, 52])  honeycomb_y(100, 122, 50, hex_web, wall_ply);
        translate([242, -0.1, 52]) honeycomb_y(84,  122, 50, hex_web, wall_ply);

        // Медальон (брендирование)
        translate([med_x, -0.1, med_z]) rotate([-90,0,0])
            linear_extrude(med_depth + 0.1) hexagon2d(med_flat);
    }
}

// ================================================================
// 3. СТЕНКА КОРОТКАЯ — 228 x 283 x 6 (с ручкой)
//    Локально: X 0..wall_ply, Y 0..inner_w, Z 0..wall_h
// ================================================================
module short_wall() {
    difference() {
        union() {
            cube([wall_ply, inner_w, wall_h]);
            // ПРОУШНЫЕ ШИПЫ в торцах (выступают в -Y и +Y)
            for (i=[0:1]) {
                y0 = i == 0 ? -corner_l : inner_w;
                translate([0, y0, tenon_h])
                    cube([wall_ply, corner_l, corner_h]);
            }
        }

        // РУЧКА (по центру короткой стенки, сквозная)
        translate([0, inner_w/2, handle_z]) hull() {
            translate([-0.1, -handle_len/2 + handle_h/2, 0])
                rotate([0,90,0]) cylinder(d=handle_h, h=wall_ply + 0.2, $fn=48);
            translate([-0.1,  handle_len/2 - handle_h/2, 0])
                rotate([0,90,0]) cylinder(d=handle_h, h=wall_ply + 0.2, $fn=48);
        }

        // Сотовая вентиляция (ниже ручки, по обе стороны)
        // honeycomb_x(w=высота по Z, h=ширина по Y)
        translate([-0.1, 16, 13])  honeycomb_x(82, 72, 50, hex_web, wall_ply);
        translate([-0.1, inner_w - 88, 13]) honeycomb_x(82, 72, 50, hex_web, wall_ply);
    }
}

// ================================================================
// 4. ПРОДОЛЬНАЯ ПЕРЕГОРОДКА — 332 x 3 x 280 (сотовая)
// ================================================================
module long_divider() {
    difference() {
        cube([long_div_l, div_ply, inner_h]);

        // СОТОВОЕ ПОЛЕ в нижней зоне (полупазы занимают верхнюю)
        translate([14, -0.1, 12])
            honeycomb_y(long_div_l - 28, 116, 50, hex_web, div_ply);

        // ПОЛУПАЗЫ под поперечные (СВЕРХУ до середины, зазор 0.1)
        for (cx = cross_x)
            translate([cx - long_div_x0 - 0.1, -0.1, inner_h/2 - 0.05])
                cube([div_ply + 0.2, div_ply + 0.2, inner_h/2 + 0.15]);
    }
}

// ================================================================
// 5. ПОПЕРЕЧНАЯ ПЕРЕГОРОДКА — 3 x 234.4 x 280 (2 шт., сотовая)
// ================================================================
module cross_divider() {
    difference() {
        cube([div_ply, cross_div_l, inner_h]);

        // СОТОВОЕ ПОЛЕ в верхней зоне (полупаз занимает нижнюю)
        // honeycomb_x(w=высота по Z, h=ширина по Y)
        translate([-0.1, 12, 150])
            honeycomb_x(116, cross_div_l - 24, 50, hex_web, div_ply);

        // ПОЛУПАЗ под продольную (СНИЗУ до середины, зазор 0.1)
        translate([-0.1, long_y - cross_div_y0 - 0.1, -0.15])
            cube([div_ply + 0.2, div_ply + 0.2, inner_h/2 + 0.15]);
    }
}

// ================================================================
// СБОРКА
// ================================================================
module assembled() {
    bottom_part();

    translate([0, 0, wall_ply - tenon_h]) long_wall();
    translate([0, wall_w, wall_ply - tenon_h]) mirror([0,1,0]) long_wall();

    translate([0, wall_ply, wall_ply - tenon_h]) short_wall();
    translate([wall_l, wall_ply, wall_ply - tenon_h]) mirror([1,0,0]) short_wall();

    translate([long_div_x0, long_y, wall_ply]) long_divider();
    for (cx = cross_x) translate([cx, cross_div_y0, wall_ply]) cross_divider();
}

// ================================================================
// ЭКСПОРТ (DXF)
// ================================================================
// projection(cut=false) bottom_part();
// projection(cut=false) rotate([-90,0,0]) long_wall();
// projection(cut=false) rotate([0,90,0]) short_wall();
// projection(cut=false) rotate([-90,0,0]) long_divider();
// projection(cut=false) rotate([0,90,0]) cross_divider();

// ================================================================
// ВИЗУАЛИЗАЦИЯ
// ================================================================
color("burlywood") assembled();

echo("МАССА (без отверстий):",
    (bottom_l*bottom_w*wall_ply + 2*wall_l*wall_h*wall_ply
     + 2*inner_w*wall_h*wall_ply + long_div_l*inner_h*div_ply
     + 2*cross_div_l*inner_h*div_ply) / 1e9 * 680, "кг");