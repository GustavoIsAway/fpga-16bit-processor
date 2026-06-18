`timescale 1ns / 1ps

module datapath #(parameter N=16)( 
    input  [2:0]    Rd_sel,
    input  [1:0]    Rf_sel,
    input           Rd_wr,
    input  [2:0]    Rm_sel,
    input  [2:0]    Rn_sel,
    input  [N-1:0]  dout,
    input  [N-1:0]  immed,
    input  [3:0]    ula_op,
    input           clk,
    input           rst,
    input           ZC_en,          // <-- novo: vem da FSM, ativo em exec_cmp
    output [N-1:0]  Rm_out,
    output [N-1:0]  Rn_out,
    output [N-1:0]  R0_out,
    output [N-1:0]  R1_out,
    output [N-1:0]  R2_out,
    output [N-1:0]  R3_out,
    output [N-1:0]  R4_out,
    output [N-1:0]  R5_out,
    output [N-1:0]  R6_out,
    output [N-1:0]  R7_out,
    output          Z_out,          // <-- agora saem os registrados
    output          C_out
);

wire [N-1:0] R0_w, R1_w, R2_w, R3_w;
wire [N-1:0] R4_w, R5_w, R6_w, R7_w;
wire [N-1:0] saida_mux;
wire [N-1:0] ula_q_out;
wire [N-1:0] rf_rm_out;
wire [N-1:0] rf_rn_out;
wire          Z_w, C_w;     // saídas combinacionais da ULA

reg           Z_r = 0;      // flag Z registrado
reg           C_r = 0;      // flag C registrado

// Registra Z e C somente quando ZC_en estiver ativo (exec_cmp)
always @(posedge clk or posedge rst) begin
    if (rst) begin
        Z_r <= 0;
        C_r <= 0;
    end else if (ZC_en) begin
        Z_r <= Z_w;
        C_r <= C_w;
    end
end

mux_4x1 #(.N(N)) mux_rf (
    .I0(rf_rm_out),
    .I1(dout),
    .I2(immed),
    .I3(ula_q_out),
    .sel(Rf_sel),
    .O0(saida_mux)
);

register_file #(.N(N)) register_f (
    .Rd(saida_mux),
    .Rd_sel(Rd_sel),
    .Rm_sel(Rm_sel),
    .Rn_sel(Rn_sel),
    .Rd_wr(Rd_wr),
    .Rm(rf_rm_out),
    .Rn(rf_rn_out),
    .clk(clk),
    .rst(rst),
    .R0(R0_w),
    .R1(R1_w),
    .R2(R2_w),
    .R3(R3_w),
    .R4(R4_w),
    .R5(R5_w),
    .R6(R6_w),
    .R7(R7_w)
);

ula #(.N(N)) _ula (
    .A(rf_rm_out),
    .B(rf_rn_out),
    .op(ula_op),
    .Q(ula_q_out),
    .Z(Z_w),
    .C(C_w)
);

assign Rm_out = rf_rm_out;
assign Rn_out = rf_rn_out;
assign R0_out = R0_w;
assign R1_out = R1_w;
assign R2_out = R2_w;
assign R3_out = R3_w;
assign R4_out = R4_w;
assign R5_out = R5_w;
assign R6_out = R6_w;
assign R7_out = R7_w;
assign Z_out  = Z_r;   // <-- saída registrada, não mais combinacional
assign C_out  = C_r;

endmodule