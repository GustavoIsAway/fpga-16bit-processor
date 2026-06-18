`timescale 1ns / 1ps


module soc #(parameter N=16) (
    input clk,
    input rst,
    // output [15:0] R0_out, R1_out, R2_out, R3_out, R4_out, R5_out, R6_out, R7_out,
    output m_led
);

wire [15:0] ROM_dout_w;
wire [15:0] Immed_w;
wire [15:0] ram_mux_O0_w;
wire [15:0] PC_q_w;
wire [3:0]  ula_op_w;
wire [2:0]  Rd_sel_w;
wire [2:0]  Rn_sel_w;
wire [2:0]  Rm_sel_w;
wire        Rd_wr_w;
wire [1:0]  RF_sel_w;
wire        ROM_en_w;
wire        RAM_we_w;
wire [1:0] RAM_sel_w;      // corrigido: era wire (1 bit), deve ser [1:0]
wire [N-1:0] RAM_dout_w;
wire [N-1:0] Rm_out_w;
wire [N-1:0] Rn_out_w;
wire        ZC_en_w;
wire        Z_w;
wire        C_w;
wire [N-1:0] SP_addr_w;
wire [N-1:0] RAM_addr_w;
wire         RAM_addr_sel_w; // corrigido: era [N-1:0], deve ser 1 bit

ram #(.N(N)) soc_ram (
    .clk(clk),
    .we(RAM_we_w),
    .din(ram_mux_O0_w),
    .addr(RAM_addr_w),
    .dout(RAM_dout_w),
    .led_out(m_led)
);

mux_2x1 #(.N(N)) soc_mux_ram (
    .I0(Rn_out_w),
    .I1(Immed_w),
    .sel(RAM_sel_w),    // apenas 1 bit usado pelo mux 2x1; ajuste se for mux 4x1
    .O0(ram_mux_O0_w)
);

mux_2x1 #(.N(N)) soc_mux_ram_addr (
    .I0(Rm_out_w),
    .I1(SP_addr_w),
    .sel(RAM_addr_sel_w),
    .O0(RAM_addr_w)
);

rom #(.N(N)) soc_rom (
    .en(ROM_en_w),
    .addr(PC_q_w),
    .dout(ROM_dout_w)
);

control_unity #(.N(N)) soc_control_unity (
    .ROM_dout(ROM_dout_w),
    .clk(clk),
    .rst(rst),
    .Z(Z_w),
    .C(C_w),
    .Immed(Immed_w),
    .PC_q(PC_q_w),
    .ula_op(ula_op_w),
    .Rd_sel(Rd_sel_w),
    .Rn_sel(Rn_sel_w),
    .Rm_sel(Rm_sel_w),
    .RF_sel(RF_sel_w),
    .ROM_en(ROM_en_w),
    .RAM_sel(RAM_sel_w),
    .RAM_we(RAM_we_w),
    .Rd_wr(Rd_wr_w),
    .ZC_en(ZC_en_w),
    .SP_addr_out(SP_addr_w),
    .RAM_addr_sel(RAM_addr_sel_w)
);

datapath #(.N(N)) soc_data_path (
    .clk(clk),
    .rst(rst),
    .Rd_sel(Rd_sel_w),
    .Rf_sel(RF_sel_w),
    .Rd_wr(Rd_wr_w),
    .Rm_sel(Rm_sel_w),
    .Rn_sel(Rn_sel_w),
    .dout(RAM_dout_w),
    .immed(Immed_w),
    .ula_op(ula_op_w),
    .ZC_en(ZC_en_w),
    .Z_out(Z_w),
    .C_out(C_w),
    .Rm_out(Rm_out_w),
    .Rn_out(Rn_out_w),
    .R0_out(R0_out),
    .R1_out(R1_out),
    .R2_out(R2_out),
    .R3_out(R3_out),
    .R4_out(R4_out),
    .R5_out(R5_out),
    .R6_out(R6_out),
    .R7_out(R7_out)
);
endmodule