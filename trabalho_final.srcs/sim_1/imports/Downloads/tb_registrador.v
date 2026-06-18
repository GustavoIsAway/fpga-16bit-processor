`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.03.2026 09:03:11
// Design Name: 
// Module Name: tb_registrador
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module tb_registrador;
    parameter N = 16;
    reg clk, rst, ld;
    reg  [N-1:0] d;
    wire [N-1:0] q;
    
    registrador #(.N(N)) dut(
        .clk(clk),
        .rst(rst),
        .ld(ld),
        .d(d),
        .q(q)
    );
    
    always #5 clk = ~clk;
    
    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0,tb_registrador);
        
        clk = 0; rst = 0; ld = 0; d = 0;
        
        #10 rst = 1;
        #10 rst = 0;
        
        #10 d = 16'hABCD;
        #10;
        
        #10 ld = 1;
        #10 ld = 0;
        
        #10 d = 16'h1234;
        
        #10 ld = 1;
        #10 ld = 0;
                
        #20 rst = 1;
        #20 rst = 0;
        
        #20 $display("Teste finalizado com sucesso!");
        $finish;
    end
endmodule
