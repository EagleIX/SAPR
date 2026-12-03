// Avalon-MM to APB bridge for the four registers of LR2.
module apb_regs_avalon
(
  input             clk,               // синхросигнал
  input             reset_n,           // сброс (0 - сброс)

  // шина Avalon-MM (со стороны процессора)
  input      [1:0]  avs_s0_address,    // номер регистра (0, 1, 2)
  input             avs_s0_read,       // процессор читает
  input             avs_s0_write,      // процессор пишет
  input      [31:0] avs_s0_writedata,  // данные для записи
  output reg [31:0] avs_s0_readdata,   // прочитанные данные
  output            avs_s0_waitrequest // 1 - подожди, обмен еще не закончен
);

// провода шины APB
reg         psel;
reg         penable;
reg         pwrite;
reg  [31:0] paddr;
reg  [31:0] pwdata;
wire [31:0] prdata;
wire        pready;
wire        pslverr;

// состояния моста
localparam IDLE   = 2'd0;  // ждем запрос от процессора
localparam SETUP  = 2'd1;  // первая фаза APB (psel = 1)
localparam ACCESS = 2'd2;  // вторая фаза APB (penable = 1), ждем pready
localparam DONE   = 2'd3;  // обмен закончен, отпускаем процессор

reg [1:0] state;

// пока обмен по APB не закончен, держим процессор (waitrequest = 1)
assign avs_s0_waitrequest = (avs_s0_read || avs_s0_write) && (state != DONE);

always @(posedge clk)
if (!reset_n)
begin
  state <= IDLE;
  psel <= 1'b0;
  penable <= 1'b0;
  pwrite <= 1'b0;
  paddr <= 32'd0;
  pwdata <= 32'd0;
  avs_s0_readdata <= 32'd0;
end
else
begin
  case (state)
    IDLE:
      if (avs_s0_read || avs_s0_write)     // пришел запрос от процессора
      begin
        psel <= 1'b1;
        penable <= 1'b0;
        pwrite <= avs_s0_write;
        paddr <= {28'd0, avs_s0_address, 2'b00};  // номер регистра -> адрес в байтах
        pwdata <= avs_s0_writedata;
        state <= SETUP;
      end

    SETUP:
    begin
      penable <= 1'b1;                     // вторая фаза
      state <= ACCESS;
    end

    ACCESS:
      if (pready)                          // слейв ответил
      begin
        avs_s0_readdata <= prdata;         // забираем данные в этом же такте (как в исправленном мастере ЛР2)
        psel <= 1'b0;
        penable <= 1'b0;
        state <= DONE;
      end

    DONE:
      state <= IDLE;                       // в этом такте процессор забирает результат
  endcase
end

// APB слейв из ЛР2 (без изменений)
apb_slave lr2_slave
(
  .pclk    (clk),
  .presetn (reset_n),
  .paddr   (paddr),
  .pwdata  (pwdata),
  .psel    (psel),
  .penable (penable),
  .pwrite  (pwrite),
  .pready  (pready),
  .pslverr (pslverr),
  .prdata  (prdata)
);

endmodule
