`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/30/2026 03:33:30 PM
// Design Name: 
// Module Name: blink_mod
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


module blink_mod(
    input BT1,
    input BT2,
    input CLK,
    output LED0
);

    reg [26:0] counter = 0;
    reg blink = 0;
    
    always @(posedge CLK) begin // while(borda de subida do clock)
        if (counter == 27'd62_499_999) begin
            counter <= 0;
            blink   <= ~blink;
        end else begin
            counter <= counter + 1;
        end
    end
        


endmodule
