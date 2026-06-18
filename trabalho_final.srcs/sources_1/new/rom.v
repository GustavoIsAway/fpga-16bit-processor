`timescale 1ns / 1ps


module rom #(parameter N=16) (
    input [N-1:0] addr,
    input en,
    output reg [N-1:0] dout
);
integer i;
reg [N-1:0] mem [0:1023];


initial begin 
    for (i = 0 ; i < 1024 ; i = i+1)begin
        mem[i] = 0;
    end   
    $readmemh("/home/gustavojr/vivado_code.hex", mem); // carrega o conteúdo
    
    
end

always @(*)
    if (en)
        dout = mem[addr];
    else 
        dout = 16'd0;

endmodule