`timescale 1ns / 1ps

module control_unity #(parameter N=16)(
    input  [15:0] ROM_dout,
    input         clk, rst,
    input         Z,
    input         C,
    output [15:0] Immed, PC_q,
    output [3:0]  ula_op,
    output [2:0]  Rd_sel, Rn_sel, Rm_sel,
    output [1:0]  RF_sel, RAM_sel,
    output        ROM_en, RAM_we, Rd_wr,
    output        ZC_en,
    output [15:0] SP_addr_out,
    output        RAM_addr_sel,
    output [15:0] SP_next_out  // expõe SP_next_w
);

wire [15:0] PC_Q_w;
wire [15:0] PC_step_reg;
wire [15:0] IR_Q_w;
wire        PC_inc_w;
wire        PC_clr_w;
wire        IR_load_w;
wire        ROM_en_w;
wire [15:0] PC_in_w;
wire        PC_sel_w;
wire        ZC_en_w;
wire SP_push_w;
wire SP_pop_w;
reg  [15:0] SP;

initial SP = 16'b0;

FSM #(.N(N)) fsm (
    .clk(clk),
    .rst(rst),
    .IR_data(IR_Q_w),
    .Immed(Immed),
    .RAM_sel(RAM_sel),
    .RAM_we(RAM_we),
    .RF_sel(RF_sel),
    .Rd_sel(Rd_sel),
    .Rn_sel(Rn_sel),
    .Rm_sel(Rm_sel),
    .Rd_wr(Rd_wr),
    .ula_op(ula_op),
    .IR_load(IR_load_w),
    .ROM_en(ROM_en_w),
    .PC_clr(PC_clr_w),
    .PC_inc(PC_inc_w),
    .PC_sel(PC_sel_w),
    .ZC_en(ZC_en_w),
    .Z(Z),
    .C(C),
    .SP_push(SP_push_w),
    .SP_pop(SP_pop_w),
    .RAM_addr_sel(RAM_addr_sel)
);

mux_2x1 #(.N(N)) mux_addr_PC(
    .I0(PC_step_reg),
    .I1(Immed),
    .sel(PC_sel_w),
    .O0(PC_in_w)
);

flip_flop_d #(.N(N)) PC (
    .rst(rst),
    .ld(PC_inc_w),
    .Q(PC_Q_w),
    .clk(clk),
    .D(PC_in_w)
);

flip_flop_d #(.N(N)) IR (
    .rst(rst),
    .clk(clk),
    .ld(IR_load_w),
    .Q(IR_Q_w),
    .D(ROM_dout)
);




assign PC_step_reg = PC_Q_w + 16'd1;
assign PC_q        = PC_Q_w;
assign ROM_en      = ROM_en_w;
assign ZC_en       = ZC_en_w;


always @(posedge clk or posedge rst) begin
    if (rst)                SP <= 16'd0;
    else if (SP_push_w) SP <= SP + 1;
    else if (SP_pop_w)  SP <= SP - 1;
    
        $display("t=%0t SP=%h SP_addr=%h SP_push=%b SP_pop=%b",
        $time,
        SP,
        SP_addr_out,
        SP_push_w,
        SP_pop_w);
end

// No pop, o endereço de leitura deve ser SP-1 (antes do decremento)
// SP_push usa SP_Q_w direto; SP_pop usa SP_Q_w-1
// Essa lógica é exposta via SP_addr_out para o mux de endereço da RAM
assign SP_addr_out = SP_pop_w ? (SP - 16'd1) : SP;
assign SP_next_out = SP_push_w ? (SP + 16'd1) :
                     SP_pop_w  ? (SP - 16'd1) : SP;
endmodule