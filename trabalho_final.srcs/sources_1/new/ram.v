`timescale 1ns / 1ps

module ram #(parameter N=16) (
    input  [N-1:0] din,
    input  [N-1:0] addr,
    input          we,
    input          clk,
    output [N-1:0] dout,
    output         led_out
);

    reg [N-1:0] memory [0:511];

    integer i;

    initial begin
        for (i = 0; i < 512; i = i + 1)
            memory[i] = 0;
    end

    always @(posedge clk) begin
        if (we) begin
            memory[addr] <= din;
        end

        $display("Memory[48] = %h", memory[48]);
    end

    assign dout = memory[addr];
    assign led_out = (memory[48] != 16'd0) ? 1'b1 : 1'b0;
endmodule