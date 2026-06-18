`timescale 1ns / 1ps
module tb_soc;

reg clk, rst;
wire [15:0] R0_out, R1_out, R2_out, R3_out, R4_out, R5_out, R6_out, R7_out;
localparam NUM_CICLOS = 200;

soc #(.N(16)) DUT (
    .clk(clk),
    .rst(rst),
    .R0_out(R0_out),
    .R1_out(R1_out),
    .R2_out(R2_out),
    .R3_out(R3_out),
    .R4_out(R4_out),
    .R5_out(R5_out),
    .R6_out(R6_out),
    .R7_out(R7_out)
);

always #5 clk = ~clk;


always @(posedge clk) begin
    $display("t=%0t rst=%b PC=%h IR=%h R0=%h R1=%h R2=%h R3=%h",
        $time, rst,
        tb_soc.DUT.soc_control_unity.PC_Q_w,
        tb_soc.DUT.soc_control_unity.IR_Q_w,
        R0_out, R1_out, R2_out, R3_out);
end

initial begin
    $dumpfile("waveform.vcd");
    $dumpvars(0, tb_soc);
    clk = 0;
    rst = 1;
    @(posedge clk);
    @(posedge clk);
    rst = 0;
    repeat(NUM_CICLOS) @(posedge clk);
    $finish;
end

endmodule