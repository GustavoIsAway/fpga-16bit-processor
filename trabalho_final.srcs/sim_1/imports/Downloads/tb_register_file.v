`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.03.2026 12:23:43
// Design Name: 
// Module Name: tb_register_file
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

module tb_register_file;
    parameter N = 16;
    reg clk, rst, Rd_wr;
    reg [N-1:0] Rd;
    reg [2:0] Rd_sel, Rm_sel, Rn_sel;
    wire [N-1:0] Rm, Rn;
    
    register_file #(.N(N)) DUT(
        .clk(clk),
        .rst(rst),
        .Rd_wr(Rd_wr),
        .Rd(Rd),
        .Rd_sel(Rd_sel),
        .Rm_sel(Rm_sel),
        .Rn_sel(Rn_sel),
        .Rm(Rm),
        .Rn(Rn)
    );
    
    always #5 clk = ~clk;
    
    integer i;
    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, tb_register_file);
        
        clk = 0; rst = 1; Rd_wr = 0; 
        Rd_sel = 0; Rm_sel = 0; Rn_sel = 0; Rd = 0;
        
        // reset inicial
        #20 rst = 0;
        
        // Escrita R0
        @(negedge clk);
        Rd_sel = 3'b000; Rd = 16'h1001; Rd_wr = 1;        
        
        // Escrita R2        
        #10 Rd_sel = 3'b010; Rd = 16'h2222;
        
        // Escrita R5        
        #10 Rd_sel = 3'b101; Rd = 16'h5555;
        
        // Escrita R7  
        #10 Rd_sel = 3'b111; Rd = 16'h7777;
        
        // Leitura de todos
        #10 Rd_wr = 0;
        
        for(i = 0; i < 4; i = i + 1)begin
            Rm_sel = i;         // Lê R0, R1, R2, R3
            Rn_sel = i + 4;     // Lê R4, R5, R6, R7
            #10;
        end
        
        #20 $display("Fim da simulação");
        $finish;
    end   
    
    
    
    
    
    
    
    
    
    
    
    

endmodule
