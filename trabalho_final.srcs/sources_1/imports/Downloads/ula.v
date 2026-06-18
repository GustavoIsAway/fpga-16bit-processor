`timescale 1ns / 1ps

module ula #(parameter N=16)(
    input  [N-1:0]     A, B,
    input  [3:0]       op,
    output reg [N-1:0] Q,
    output reg         Z,
    output reg         C
);

wire [N-1:0] s_mul;
assign s_mul = A * B;

always @(*) begin
    Z = 0;
    C = 0;
    case (op)
        4'b0100: Q = A + B;
        4'b0101: Q = A - B;
        4'b0110: Q = s_mul[N-1:0];
        4'b0111: Q = A & B;
        4'b1000: Q = A | B;
        4'b1001: Q = ~A;
        4'b1010: Q = A ^ B;
        4'b1011: begin          // CMP
            Q = A - B;
            if (A == B) Z = 1;
            if (A <  B) C = 1;
        end
        default: Q = {N{1'b0}};
    endcase
end

endmodule