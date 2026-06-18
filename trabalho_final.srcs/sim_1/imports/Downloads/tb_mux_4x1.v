`timescale 1ns / 1ps

module tb_mux4x1;
    parameter N=1;
    reg  [N-1:0] I0,I1,I2,I3;
    reg  [1:0] sel;
    wire [N-1:0] O0;
    
    mux_4x1 #(.N(N)) DUT(
        .I0(I0),
        .I1(I1),
        .I2(I2),
        .I3(I3),
        .sel(sel),
        .O0(O0)
    );
    
    integer i;    
    initial begin
        I0 = 16'h1111; I1 = 16'h2222; I2 = 16'h3333; I3 = 16'h4444;
        
        for(i = 0; i < 4; i = i + 1)begin
            sel = i;
            #10;
            $display("|Sel: %b | Saida: %h",sel,O0);
        end 
        #10;
        $display("Fim da simulação");
        $finish;
    end
endmodule