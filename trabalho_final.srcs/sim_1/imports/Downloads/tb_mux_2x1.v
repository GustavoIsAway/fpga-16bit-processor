`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.03.2026 17:01:52
// Design Name: 
// Module Name: tb_mux_2x1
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

module tb_mux_2x1;
    parameter N = 16;
    reg  [N-1:0] I0, I1;
    reg  sel;
    wire [N-1:0] O0;
    
    mux_2x1 #(.N(N)) DUT(
        .I0(I0),
        .I1(I1),
        .sel(sel),
        .O0(O0)
    );
    
    initial begin
        I0 = 16'hAAAA;
        I1 = 16'hBBBB;
        
        sel = 0;
        #10;
        
        sel = 1;
        #10;
        
        I1 = 16'hCCCC;
        #10;
     
        $display("Fim da simulação");             
    end
endmodule














