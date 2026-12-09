// ================================================================
// Экспорт деталей ящика v3.0 в DXF для ЧПУ
// Геометрия берётся ИЗ 03_MODEL.scad (use) — расхождений быть не может.
//
//   openscad.com -o dxf/01_bottom.dxf        -D "PART=1" 06_DXF_EXPORT.scad   # 344 x 240
//   openscad.com -o dxf/02_long_wall.dxf     -D "PART=2" 06_DXF_EXPORT.scad   # 344 x 283
//   openscad.com -o dxf/03_short_wall.dxf    -D "PART=3" 06_DXF_EXPORT.scad   # 283 x 240
//   openscad.com -o dxf/04_long_divider.dxf  -D "PART=4" 06_DXF_EXPORT.scad   # 332 x 280
//   openscad.com -o dxf/05_cross_divider.dxf -D "PART=5" 06_DXF_EXPORT.scad   # 280 x 234.4
//
// Перед projection деталь РАЗВЁРТЫВАЕТСЯ в плоскость XY.
// ================================================================

use <03_MODEL.scad>

PART = undef;

if (PART == 1) projection(cut=false) bottom_part();
if (PART == 2) projection(cut=false) rotate([-90,0,0]) long_wall();
if (PART == 3) projection(cut=false) rotate([0,90,0]) short_wall();
if (PART == 4) projection(cut=false) rotate([-90,0,0]) long_divider();
if (PART == 5) projection(cut=false) rotate([0,90,0]) cross_divider();