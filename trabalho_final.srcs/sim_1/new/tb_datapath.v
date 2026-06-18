`timescale 1ns / 1ps
module tb_datapath;
    reg        clk;
    reg [15:0] immed;
    reg [15:0] dout;
    reg  [1:0] Rf_sel;
    reg  [3:0] ula_op;
    reg  [2:0] Rd_sel;
    reg        Rd_wr;
    reg  [2:0] Rm_sel;
    reg  [2:0] Rn_sel;
    reg        rst;

    wire [15:0] datapath_rm;
    wire [15:0] datapath_rn;
    wire [15:0] datapath_rd;

    initial clk = 0;
    always #5 clk = ~clk;

    datapath #(.N(16)) DUT (
        .Rd_sel(Rd_sel),
        .Rn_sel(Rn_sel),
        .Rm_sel(Rm_sel),
        .Rf_sel(Rf_sel),
        .Rd_wr(Rd_wr),
        .dout(dout),
        .immed(immed),
        .ula_op(ula_op),
        .clk(clk),
        .rst(rst)
    );

    initial begin
        $dumpfile("waveform_datapath.vcd");
        $dumpvars(0, tb_datapath);

        // Inicializa todos os sinais
        rst    = 1;
        Rd_wr  = 0;
        Rf_sel = 0;
        ula_op = 0;
        Rd_sel = 0;
        Rm_sel = 0;
        Rn_sel = 0;
        immed  = 0;
        dout   = 0;

        @(posedge clk); #1;
        rst = 0;

        // MOV R0, #3  →  R0 = 3
        @(negedge clk);
        Rf_sel = 2'd2;       // mux seleciona immed
        Rd_wr  = 1'b1;
        Rd_sel = 3'd0;
        immed  = 16'd3;

        // MOV R1, #8  →  R1 = 8
        @(negedge clk);
        Rd_sel = 3'd1;
        immed  = 16'd8;

        // ADD R2, R0, R1  →  R2 = R0 + R1 = 11
        @(negedge clk);
        Rf_sel = 2'd3;       // mux seleciona saída da ULA
        ula_op = 4'b0100;    // ADD
        Rd_sel = 3'd2;
        Rm_sel = 3'd0;       // A = R0
        Rn_sel = 3'd1;       // B = R1
        Rd_wr  = 1'b1;

        // Aguarda flanco escrever R2
        @(posedge clk); #1;
        Rd_wr = 0;

        // Aponta Rm→R2, Rn→R1 para ler valores escritos
        Rm_sel = 3'd2;
        Rn_sel = 3'd1;
        #1;

        $display("| R0+R1 esperado: 11 |");
        $display("| R2 (Rm): %0d | R1 (Rn): %0d |", datapath_rm, datapath_rn);

        $finish;
    end
endmodule