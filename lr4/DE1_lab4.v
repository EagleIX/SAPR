// файл верхнего уровня проекта (плата DE1, Cyclone II EP2C20F484C7)
// соединяет процессорную систему nios_system (собрана в Qsys)
// с элементами платы
module DE1_lab4
(
  input         CLOCK_50,   // тактовый генератор 50 МГц
  input  [3:0]  KEY,        // кнопки (0 - нажата), KEY[0] - сброс, KEY[3:1] - в процессор
  input  [9:0]  SW,         // переключатели
  output [9:0]  LEDR,       // красные светодиоды
  output [7:0]  LEDG,       // зеленые светодиоды
  output [6:0]  HEX0,       // индикатор: младшая цифра выбранного регистра
  output [6:0]  HEX1,       // индикатор: старшая цифра выбранного регистра
  output [6:0]  HEX2, HEX3  // не используются
);

wire [7:0] hex_bcd;         // две цифры для индикаторов от процессора

// процессорная система
nios_system u0
(
  .clk_clk         (CLOCK_50),
  .reset_reset_n   (KEY[0]),
  .switches_export (SW[7:0]),
  .ledr_export     (LEDR),
  .ledg_export     (LEDG),
  .hex_bcd_export  (hex_bcd),
  .keys_export     (KEY[3:1])   // ЛР4: кнопки KEY1-KEY3
);

// собственные модули - дешифраторы для индикаторов
hex7seg h0 (.bcd(hex_bcd[3:0]), .seg(HEX0));
hex7seg h1 (.bcd(hex_bcd[7:4]), .seg(HEX1));

// неиспользуемые индикаторы гасим (сегмент горит от 0, поэтому подаем все 1)
assign HEX2 = 7'h7F;
assign HEX3 = 7'h7F;

endmodule
