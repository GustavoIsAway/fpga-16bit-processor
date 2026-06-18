`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/12/2026 02:55:16 PM
// Design Name: 
// Module Name: flip_flop_d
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


module flip_flop_d #(parameter N=16) (
    input [15:0] D, 
    input ld, clk, rst,
    output [15:0] Q
);

reg [N-1:0] Q_data;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        Q_data <= 16'd0;
    end
    else if (ld) begin
        Q_data <= D;
    end
end


assign Q = Q_data;

endmodule
