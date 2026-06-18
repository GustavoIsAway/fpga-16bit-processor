`timescale 1ns / 1ps

module tb_fsm;
    parameter N = 16;

    // Inputs
    reg  [N-1:0] IR;
    reg          clk;
    reg          rst;

    // Outputs da FSM
    wire        ROM_en_w;
    wire        PC_clr_w;
    wire        PC_inc_w;
    wire        IR_load_w;
    wire [N-1:0] Immed_w;
    wire        RAM_sel_w;
    wire        RAM_we_w;
    wire [1:0]  RF_sel_w;
    wire [2:0]  Rd_sel_w;
    wire        Rd_wr_w;
    wire [2:0]  Rm_sel_w;
    wire [2:0]  Rn_sel_w;
    wire [3:0]  ula_op_w;

    // Outputs do datapath
    wire [N-1:0] Rm_out_w;
    wire [N-1:0] Rn_out_w;
    wire [N-1:0] R0_out_w, R1_out_w, R2_out_w, R3_out_w;
    wire [N-1:0] R4_out_w, R5_out_w, R6_out_w, R7_out_w;

    // dout da RAM (não instanciada)
    wire [N-1:0] dout_w;
    assign dout_w = 16'h0000;

    // ── FSM ──────────────────────────────────────────────────────────────
    FSM #(.N(N)) DUT (
        .clk    (clk),
        .rst    (rst),
        .IR_data(IR),
        .ROM_en (ROM_en_w),
        .PC_clr (PC_clr_w),
        .PC_inc (PC_inc_w),
        .IR_load(IR_load_w),
        .Immed  (Immed_w),
        .RAM_sel(RAM_sel_w),
        .RAM_we (RAM_we_w),
        .RF_sel (RF_sel_w),
        .Rd_sel (Rd_sel_w),
        .Rd_wr  (Rd_wr_w),
        .Rm_sel (Rm_sel_w),
        .Rn_sel (Rn_sel_w),
        .ula_op (ula_op_w)
    );

    // ── DATAPATH ─────────────────────────────────────────────────────────
    datapath #(.N(N)) datapath_m (
        .clk    (clk),
        .rst    (rst),
        .Rd_sel (Rd_sel_w),
        .Rn_sel (Rn_sel_w),
        .Rm_sel (Rm_sel_w),
        .Rf_sel (RF_sel_w),
        .Rd_wr  (Rd_wr_w),
        .dout   (dout_w),
        .immed  (Immed_w),
        .ula_op (ula_op_w),
        .Rm_out (Rm_out_w),
        .Rn_out (Rn_out_w),
        .R0_out (R0_out_w),
        .R1_out (R1_out_w),
        .R2_out (R2_out_w),
        .R3_out (R3_out_w),
        .R4_out (R4_out_w),
        .R5_out (R5_out_w),
        .R6_out (R6_out_w),
        .R7_out (R7_out_w)
    );

    // ── Clock ─────────────────────────────────────────────────────────────
    initial clk = 0;
    always #5 clk = ~clk;

    // ── Stimulus ──────────────────────────────────────────────────────────
    initial begin
        $dumpfile("waveform_FSM.vcd");
        $dumpvars(0, tb_fsm);

        IR  = 16'h0000;
        rst = 1;
        
        // Mantém reset por 2 bordas de subida para garantir estado inicial limpo
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;

        @(posedge clk); #1;
        @(posedge clk); #1;
        @(negedge clk);
        IR = 16'b0001_1_000_00000101;   // MOV R0, #5
        repeat(3) @(posedge clk); #1;

        @(posedge clk); #1;
        @(posedge clk); #1;
        @(negedge clk);
        IR = 16'b0001_1_001_00001001;   // MOV R1, #9
        repeat(3) @(posedge clk); #1;

        @(posedge clk); #1;
        @(posedge clk); #1;
        @(negedge clk);
        IR = 16'b0100_0_010_000_001_00;  // ADD R2, R0, R1
        repeat(3) @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;


        $finish;
    end
endmodule