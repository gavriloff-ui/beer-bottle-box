// OpenSCAD 3D-модель разборного ящика для бутылок
// Рендеринг: F5 (предпросмотр), F6 (рендер), экспорт STL/DXF

// ============================================================
// ПАРАМЕТРЫ (меняйте здесь)
// ============================================================

// Бутылка
bottle_d = 93;      // диаметр бутылки, мм
bottle_h = 265;     // высота бутылки, мм
neck_d = 27;        // диаметр горлышка (бугель), мм

// Компоновка
cols = 2;           // бутылок по ширине
rows = 3;           // бутылок по длине
layers = 1;         // слоёв (ярусов) — 1 или 2

// Материал
ply = 9;            // толщина фанеры, мм
ply_gap = 0.2;      // технологический зазор при сборке, мм

// Вентиляция
vent_d_wall = 12;   // диаметр отверстий в стенках, мм
vent_d_top = 10;    // диаметр отверстий в крышке/дне, мм

// Minifix (экцентриковые зажимки)
minifix_d = 15;     // диаметр втулки, мм
minifix_depth = 12; // глубина втулки, мм
minifix_from_edge = 18; // отступ от края до центра втулки, мм

// Пазы для дна/крышки
groove_w = ply;     // ширина паза = толщина фанеры
groove_d = 4;       // глубина паза, мм

// ============================================================
// ВЫЧИСЛЯЕМЫЕ РАЗМЕРЫ
// ============================================================

// Межосевые расстояния
pitch = bottle_d + 3;  // 96 мм

// Внутренние размеры
inner_w = cols * pitch + 20;  // 212 мм
inner_l = rows * pitch + 20;  // 308 мм
inner_h = bottle_h + 15;      // 280 мм (зазор 15 мм сверху)

// Внешние размеры
outer_w = inner_w + 2*ply;    // 230 мм
outer_l = inner_l + 2*ply;    // 326 мм
outer_h = inner_h + 2*ply;    // 298 мм

// Перегородки
long_part_h = inner_h - ply;  // 271 мм (в паз дна/крышки)
long_part_l = inner_l - 2*ply; // 288 мм
cross_part_h = inner_h - ply; // 271 мм
cross_part_w = inner_w - 2*ply; // 192 мм

// ============================================================
// МОДУЛИ
// ============================================================

// Паз по краю детали
module groove_edge(len, w=ply, d=groove_d) {
    translate([0, -w/2, 0])
        cube([len, w, d]);
}

// Втулка Minifix в стенке
module minifix_socket(pos_x, pos_y, flip=false) {
    // pos_x, pos_y — координаты центра втулки относительно угла детали
    // flip=true — втулка смотрит вверх (в дно/крышку), false — вниз
    translate([pos_x, pos_y, flip ? 0 : ply - minifix_depth])
        cylinder(d=minifix_d, h=minifix_depth, $fn=24);
}

// Дюбель в дне/крышке
module dowel_hole(pos_x, pos_y) {
    translate([pos_x, pos_y, 0])
        cylinder(d=8, h=ply, $fn=24);
}

// Вентиляционное отверстие
module vent_hole(pos_x, pos_y, d=vent_d_wall, h=ply) {
    translate([pos_x, pos_y, 0])
        cylinder(d=d, h=h, $fn=24);
}

// ============================================================
// ДЕТАЛИ
// ============================================================

// 1. ДНО
module bottom_part() {
    difference() {
        // Основная плита
        translate([-ply/2, -ply/2, 0])
            cube([outer_l, outer_w, ply]);
        
        // Пазы под стенки (внутренний контур)
        translate([ply - groove_d, ply, 0])
            cube([inner_l, groove_w, ply]);
        translate([ply - groove_d, ply + inner_w + groove_w, 0])
            cube([inner_l, groove_w, ply]);
        translate([ply, ply - groove_d, 0])
            cube([groove_w, inner_w, ply]);
        translate([ply + inner_l + groove_w, ply - groove_d, 0])
            cube([groove_w, inner_w, ply]);
        
        // Отверстия для дюбелей Minifix (в пазах под длинные стенки)
        // 4 дюбеля на каждую длинную стенку = 8 шт.
        for (i = [0:1], j = [0:3]) {
            x = ply + groove_w + minifix_from_edge + j * (inner_l - 2*minifix_from_edge) / 3;
            y = i * (inner_w + 2*groove_w + ply);
            dowel_hole(x, y);
        }
        // 2 дюбеля на каждую короткую стенку = 4 шт.
        for (i = [0:1], j = [0:1]) {
            x = i * (inner_l + 2*groove_w + ply);
            y = ply + groove_w + minifix_from_edge + j * (inner_w - 2*minifix_from_edge);
            dowel_hole(x, y);
        }
        
        // Вентиляция дна (6 отверстий под бутылки)
        for (c = [0:cols-1], r = [0:rows-1]) {
            vx = ply + 10 + c * pitch + pitch/2;
            vy = ply + 10 + r * pitch + pitch/2;
            vent_hole(vx, vy, vent_d_top, ply);
        }
    }
}

// 2. КРЫШКА
module top_part() {
    translate([0, 0, outer_h - ply])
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
            
            // Дюбели для втулок Minifix (аналогично дну)
            for (i = [0:1], j = [0:3]) {
                x = ply + groove_w + minifix_from_edge + j * (inner_l - 2*minifix_from_edge) / 3;
                y = i * (inner_w + 2*groove_w + ply);
                dowel_hole(x, y);
            }
            for (i = [0:1], j = [0:1]) {
                x = i * (inner_l + 2*groove_w + ply);
                y = ply + groove_w + minifix_from_edge + j * (inner_w - 2*minifix_from_edge);
                dowel_hole(x, y);
            }
            
            // Вентиляция крышки
            for (c = [0:cols-1], r = [0:rows-1]) {
                vx = ply + 10 + c * pitch + pitch/2;
                vy = ply + 10 + r * pitch + pitch/2;
                vent_hole(vx, vy, vent_d_top, ply);
            }
        }
}

// 3. ДЛИННАЯ БОКОВАЯ СТЕНКА (2 шт.)
module long_wall() {
    difference() {
        translate([-ply/2, 0, ply])
            cube([outer_l, ply, inner_h]);
        
        // Паз под дно
        translate([ply - groove_d, -ply/2, 0])
            cube([inner_l, ply, groove_d]);
        // Паз под крышку
        translate([ply - groove_d, -ply/2, inner_h - groove_d])
            cube([inner_l, ply, groove_d]);
        // Пазы под продольную перегородку (по центру высоты)
        pg_y = (inner_h - cross_part_h) / 2;
        translate([ply - groove_d, -ply/2, ply + pg_y])
            cube([inner_l, ply, groove_d]);
        
        // Втулки Minifix для дна (4 шт.) — внизу
        for (j = [0:3]) {
            x = ply + groove_w + minifix_from_edge + j * (inner_l - 2*minifix_from_edge) / 3;
            minifix_socket(x, ply/2, false);
        }
        // Втулки Minifix для крышки (4 шт.) — вверху
        for (j = [0:3]) {
            x = ply + groove_w + minifix_from_edge + j * (inner_l - 2*minifix_from_edge) / 3;
            minifix_socket(x, ply/2, true);
        }
        
        // Вентиляция: 6 отверстий в 2 ряда по 3
        for (r = [0:1], c = [0:2]) {
            vx = ply + groove_w + 30 + c * 80;
            vy = ply/2;
            vz = 50 + r * 100;
            translate([vx, vy, vz])
                cylinder(d=vent_d_wall, h=ply, $fn=24);
        }
    }
}

// 4. КОРОТКАЯ БОКОВАЯ СТЕНКА (2 шт.)
module short_wall() {
    difference() {
        translate([0, -ply/2, ply])
            cube([ply, outer_w, inner_h]);
        
        // Паз под дно
        translate([-ply/2, ply - groove_d, 0])
            cube([ply, inner_w, groove_d]);
        // Паз под крышку
        translate([-ply/2, ply - groove_d, inner_h - groove_d])
            cube([ply, inner_w, groove_d]);
        // Пазы под поперечные перегородки
        pg_y = (inner_h - cross_part_h) / 2;
        translate([-ply/2, ply - groove_d, ply + pg_y])
            cube([ply, inner_w, groove_d]);
        
        // Втулки Minifix для дна (2 шт.)
        for (j = [0:1]) {
            y = ply + groove_w + minifix_from_edge + j * (inner_w - 2*minifix_from_edge);
            minifix_socket(ply/2, y, false);
        }
        // Втулки Minifix для крышки (2 шт.)
        for (j = [0:1]) {
            y = ply + groove_w + minifix_from_edge + j * (inner_w - 2*minifix_from_edge);
            minifix_socket(ply/2, y, true);
        }
        
        // Вентиляция: 4 отверстия в 2 ряда по 2
        for (r = [0:1], c = [0:1]) {
            vx = ply/2;
            vy = ply + groove_w + 30 + c * 60;
            vz = 50 + r * 100;
            translate([vx, vy, vz])
                cylinder(d=vent_d_wall, h=ply, $fn=24);
        }
    }
}

// 5. ПРОДОЛЬНАЯ ПЕРЕГОРОДКА (1 шт.) — центральная, разделяет 2 ряда
module long_divider() {
    difference() {
        // Высота = inner_h - ply (входит в пазы стенок)
        // Длина = inner_l - 2*ply (между внутренними гранями коротких стенок)
        translate([ply, (outer_w - ply)/2, ply])
            cube([long_part_l, ply, long_part_h]);
        
        // Отверстия под бутылки (3 шт. в ряд)
        hole_d = bottle_d + 4; // зазор 2 мм с каждой стороны
        for (r = [0:rows-1]) {
            hx = ply + 10 + r * pitch + pitch/2;
            hy = ply/2;
            hz = (long_part_h - bottle_h) / 2;
            translate([hx, hy, hz])
                cylinder(d=hole_d, h=ply + 2, $fn=48);
        }
        
        // Пазы под поперечные перегородки (пересечение посередине)
        // 2 паза под 2 поперечные перегородки
        for (c = [0:1]) {
            cx = ply + 10 + (c+0.5) * pitch + pitch/2 - ply/2;
            translate([cx, -ply/2, 0])
                cube([ply, ply + 2, long_part_h]);
        }
    }
}

// 6. ПОПЕРЕЧНЫЕ ПЕРЕГОРОДКИ (2 шт.) — делят на 3 секции
module cross_divider() {
    difference() {
        // Ширина = inner_w - 2*ply, высота = inner_h - ply
        translate([ply, ply, ply])
            cube([ply, cross_part_w, cross_part_h]);
        
        // Отверстия под 3 бутылки
        hole_d = bottle_d + 4;
        for (c = [0:cols-1]) {
            hx = ply/2;
            hy = ply + 10 + c * pitch + pitch/2;
            hz = (cross_part_h - bottle_h) / 2;
            translate([hx, hy, hz])
                cylinder(d=hole_d, h=ply + 2, $fn=48);
        }
        
        // Паз под продольную перегородку (в центре)
        translate([-ply/2, cross_part_w/2 - ply/2, 0])
            cube([ply*2, ply, cross_part_h]);
    }
}

// ============================================================
// СБОРКА ДЛЯ ПРОСМОТРА
// ============================================================

module assembled() {
    // Дно
    bottom_part();
    
    // Стенки
    long_wall();                           // левая длинная
    translate([0, outer_w - ply, 0]) long_wall();  // правая длинная
    short_wall();                          // передняя короткая
    translate([outer_l - ply, 0, 0]) short_wall(); // задняя короткая
    
    // Перегородки
    long_divider();
    cross_divider();
    translate([0, 0, 0]) cross_divider(); // вторая поперечная (смещена по X)
    // Правильное позиционирование поперечных:
    // Первая: между левой стенкой и продольной перегородкой
    // Вторая: между продольной перегородкой и правой стенкой
    
    // Крышка
    top_part();
}

// Правильная сборка с позиционированием перегородок
module assembled_correct() {
    bottom_part();
    
    // Стенки
    long_wall();                           // X=0
    translate([0, outer_w - ply, 0]) long_wall();  // X=0, Y=outer_w-ply
    short_wall();                          // X=0, Y=0
    translate([outer_l - ply, 0, 0]) short_wall(); // X=outer_l-ply
    
    // Продольная перегородка: по центру ширины
    translate([ply, (outer_w - ply)/2, ply]) long_divider();
    
    // Поперечные перегородки: делят длину на 3 равные части
    // Позиция 1: на 1/3 длины от левой стенки
    // Позиция 2: на 2/3 длины от левой стенки
    // Но они должны вставать в пазы продольной перегородки
    // Продольная перегородка имеет пазы в её середине и на 1/3, 2/3?
    // Нет — поперечные стоят перпендикулярно продольной
    
    // Пересчитаем: продольная перегородка идёт вдоль Y (длины)
    // Поперечные идут вдоль X (ширины)
    // Их 2 шт., делят длину на 3 части
    // Координаты центров поперечных: inner_l/3 и 2*inner_l/3 от левой стенки
    // Но с учётом пазов в продольной перегородке...
    
    // Упрощённо: ставим их на расстоянии pitch*1 и pitch*2 от левой стенки
    translate([ply + pitch, ply, ply]) cross_divider();
    translate([ply + 2*pitch, ply, ply]) cross_divider();
    
    top_part();
}

// ============================================================
// ЭКСПОРТ ДЕТАЛЕЙ ДЛЯ ЧПУ (DXF — 2D контуры)
// ============================================================

// Раскомментируйте нужную деталь для экспорта:
// projection(cut=false) bottom_part();
// projection(cut=false) top_part();
// projection(cut=false) long_wall();
// projection(cut=false) short_wall();
// projection(cut=false) long_divider();
// projection(cut=false) cross_divider();

// ============================================================
// ВИЗУАЛИЗАЦИЯ
// ============================================================

// Цвета для превью
color("burlywood") assembled_correct();

// Для получения габаритов в консоли:
echo("ВНЕШНИЕ ГАБАРИТЫ:", outer_l, outer_w, outer_h);
echo("ВНУТРЕННИЕ ГАБАРИТЫ:", inner_l, inner_w, inner_h);
echo("ПЕРЕГОРОДКИ: продольная", long_part_l, "x", long_part_h, "поперечные", cross_part_w, "x", cross_part_h);
echo("МАССА ФАНЕРЫ (примерно):", (outer_l*outer_w*2 + outer_l*inner_h*2 + outer_w*inner_h*2 + long_part_l*long_part_h + 2*cross_part_w*cross_part_h) * ply / 1e9 * 680, "кг");
