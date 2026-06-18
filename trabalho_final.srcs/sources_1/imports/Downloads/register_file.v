`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.03.2026 11:42:41
// Design Name: 
// Module Name: register_file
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

module register_file #(parameter N=16)(
    input clk, rst, Rd_wr,
    input [2:0] Rd_sel, Rm_sel, Rn_sel,
    input [N-1:0] Rd,
    output [N-1:0] Rm, Rn, R0, R1, R2, R3, R4, R5, R6, R7
);

    reg [N-1:0] registers [0:7];
    integer i;
    
    always @(posedge clk) begin
        if(rst)begin
            for(i = 0; i < 8; i = i + 1)begin
                registers[i] <= {N{1'b0}}; // registers[i] <= 0;
            end
        end else if(Rd_wr) begin
            registers[Rd_sel] <= Rd;
        end
    end
    
    assign Rm = registers[Rm_sel];
    assign Rn = registers[Rn_sel];
    assign R0 = registers[0];
    assign R1 = registers[1];
    assign R2 = registers[2];
    assign R3 = registers[3];
    assign R4 = registers[4];
    assign R5 = registers[5];
    assign R6 = registers[6];
    assign R7 = registers[7];
    
endmodule





















