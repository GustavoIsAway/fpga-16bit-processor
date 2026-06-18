`timescale 1ns / 1ps

module FSM #(parameter N=16) (
    input            clk,
    input            rst,
    input  [N-1:0]   IR_data,
    input            Z,        
    input            C,  
    
    output           ROM_en,
    output           PC_clr,
    output           PC_inc,
    output           IR_load,
    output [N-1:0]   Immed,
    output [1:0]     RAM_sel,
    output           RAM_we,
    output [1:0]     RF_sel,
    output [2:0]     Rd_sel,
    output           Rd_wr,
    output [2:0]     Rm_sel,
    output [2:0]     Rn_sel,
    output [3:0]     ula_op,
    output           PC_sel,
    output           ZC_en,
    output           SP_push,
    output           SP_pop,
    output           RAM_addr_sel
);

localparam  init        = 8'd0,
            fetch       = 8'd1,
            decode      = 8'd2,
            exec_nop    = 8'd3,
            exec_halt   = 8'd4,
            exec_mov    = 8'd5,
            exec_load   = 8'd6,
            exec_store  = 8'd7,
            exec_ula    = 8'd8,
            exec_jmp    = 8'd9,
            exec_cmp    = 8'd10, 
            exec_jeq    = 8'd11,
            exec_jlt    = 8'd12,
            exec_jgt    = 8'd13,
            exec_psh    = 8'd14,
            exec_psh2   = 8'd15,
            exec_pop    = 8'd16,
            exec_pop2   = 8'd17;

reg [7:0] ps, ns;

reg           ROM_en_r;
reg           PC_clr_r;
reg           PC_inc_r;
reg           IR_load_r;
reg [N-1:0]   Immed_r;
reg [1:0]     RAM_sel_r;
reg           RAM_we_r;
reg [1:0]     RF_sel_r;
reg [2:0]     Rd_sel_r;
reg           Rd_wr_r;
reg [2:0]     Rm_sel_r;
reg [2:0]     Rn_sel_r;
reg [3:0]     ula_op_r;
reg           PC_sel_r;
reg           ZC_en_r;
reg           RAM_addr_sel_r;
reg           SP_push_r;
reg           SP_pop_r;

assign ROM_en       = ROM_en_r;
assign PC_clr       = PC_clr_r;
assign PC_inc       = PC_inc_r;
assign IR_load      = IR_load_r;
assign Immed        = Immed_r;
assign RAM_sel      = RAM_sel_r;
assign RAM_addr_sel = RAM_addr_sel_r;
assign RAM_we       = RAM_we_r;
assign RF_sel       = RF_sel_r;
assign Rd_sel       = Rd_sel_r;
assign Rd_wr        = Rd_wr_r;
assign Rm_sel       = Rm_sel_r;
assign Rn_sel       = Rn_sel_r;
assign ula_op       = ula_op_r;
assign PC_sel       = PC_sel_r;
assign ZC_en        = ZC_en_r;
assign SP_push      = SP_push_r;
assign SP_pop       = SP_pop_r;

// Registro de estado
always @(posedge clk or posedge rst) begin
    if (rst) begin
        ps <= init;
    end else begin
        ps <= ns;
    end
end

// Lógica de próximo estado (combinacional)
always @(*) begin
    case (ps)
        init:  ns = fetch;
        fetch: ns = decode;
        decode: begin
            ns = exec_nop;
            case (IR_data[15:12])
                4'b0000: begin
                    if (IR_data[11] == 1) begin
                        case (IR_data[1:0])
                            2'b00: ns = exec_jmp;
                            2'b01: ns = exec_jeq;
                            2'b10: ns = exec_jlt;
                            2'b11: ns = exec_jgt;
                        endcase
                    end else begin
                        case (IR_data[1:0])
                            2'b10: ns = exec_pop;
                            2'b01: ns = exec_psh;
                            2'b11: ns = exec_cmp;
                            default: ns = exec_nop;
                        endcase
                    end
                end
                4'b1111: ns = exec_halt;
                4'b0001: ns = exec_mov;
                4'b0010: ns = exec_store;
                4'b0011: ns = exec_load;
                4'b0100, 4'b0101, 4'b0110, 4'b0111,
                4'b1000, 4'b1001, 4'b1010: ns = exec_ula;
                default: ns = exec_nop;
            endcase
        end 
        exec_nop   : ns = fetch;
        exec_halt  : ns = exec_halt;
        exec_mov   : ns = fetch;
        exec_load  : ns = fetch;
        exec_store : ns = fetch;
        exec_ula   : ns = fetch;
        exec_jmp   : ns = fetch;
        exec_cmp   : ns = fetch;
        exec_jeq   : ns = fetch;
        exec_jlt   : ns = fetch;
        exec_jgt   : ns = fetch;
        exec_psh   : ns = exec_psh2;
        exec_pop   : ns = exec_pop2;
        exec_psh2  : ns = fetch;
        exec_pop2  : ns = fetch;
        default    : ns = init;
    endcase
end

// Lógica de saída (combinacional)
always @(*) begin
    PC_clr_r       = 0;
    PC_inc_r       = 0;
    ROM_en_r       = 0;
    IR_load_r      = 0;
    RAM_sel_r      = 2'b00;
    Immed_r        = 16'b0;
    RAM_we_r       = 0;
    RF_sel_r       = 2'b00;
    Rd_sel_r       = 3'b000;
    Rd_wr_r        = 0;
    Rm_sel_r       = 3'b000;
    Rn_sel_r       = 3'b000;
    ula_op_r       = 4'b0000;
    PC_sel_r       = 0;
    ZC_en_r        = 0;
    RAM_addr_sel_r = 0;
    SP_push_r      = 0;
    SP_pop_r       = 0;

    case (ps)
        init: begin
            PC_clr_r = 1;
        end

        fetch: begin
            PC_inc_r  = 1;
            ROM_en_r  = 1;
            IR_load_r = 1;
        end

        decode: begin
            // Nenhum sinal ativo
        end

        exec_nop: begin
            // NOP
        end

        exec_halt: begin
            // HALT
        end

        exec_mov: begin
            Rd_sel_r = IR_data[10:8];
            Rm_sel_r = IR_data[7:5];
            if (IR_data[11] == 1) begin
                Immed_r  = {8'h00, IR_data[7:0]};
                RF_sel_r = 2'b10;
            end else begin
                RF_sel_r = 2'b00;
            end
            Rd_wr_r = 1;
        end

        exec_load: begin
            Rd_sel_r = IR_data[10:8];
            Rm_sel_r = IR_data[7:5];    
            RF_sel_r = 2'b01;
            RAM_addr_sel_r = 0;
            Rd_wr_r  = 1;
        end
    
        exec_store: begin
            if (IR_data[11] == 1) begin
                Rm_sel_r  = IR_data[7:5];
                Immed_r   = {8'h00, {IR_data[10:8], IR_data[4:0]}};
                RF_sel_r  = 2'b10;
                RAM_we_r  = 1;
                RAM_sel_r = 2'b01;
            end else begin
                Rm_sel_r  = IR_data[7:5];
                Rn_sel_r  = IR_data[4:2];
                RF_sel_r  = 2'b00;
                RAM_we_r  = 1;
                RAM_sel_r = 2'b00;
            end
        end

        exec_ula: begin
            Rd_sel_r = IR_data[10:8];
            Rm_sel_r = IR_data[7:5];
            Rn_sel_r = IR_data[4:2];
            RF_sel_r = 2'b11;
            Rd_wr_r  = 1;
            ula_op_r = IR_data[15:12];
            if (IR_data[15:12] == 4'b1001) begin
                Rn_sel_r = 3'b000;
            end
        end
        
        exec_jmp: begin
            PC_sel_r = 1;
            PC_inc_r = 1;
            Immed_r  = {7'd0, IR_data[10:2]};
        end
        
        exec_cmp: begin
            Rm_sel_r = IR_data[7:5];
            Rn_sel_r = IR_data[4:2];
            ula_op_r = 4'b1011;
            Rd_wr_r  = 0;
            ZC_en_r  = 1;
        end
        
        exec_jeq: begin
            if (Z == 1 && C == 0) begin
                PC_sel_r = 1;
                PC_inc_r = 1;
            end else begin
                PC_inc_r = 1;
            end
            Immed_r = {7'd0, IR_data[10:2]};
        end

        exec_jlt: begin
            if (Z == 0 && C == 1) begin
                PC_sel_r = 1;
                PC_inc_r = 1;
            end else begin
                PC_inc_r = 1;
            end
            Immed_r = {7'd0, IR_data[10:2]};
        end
        
        exec_jgt: begin
            if (Z == 0 && C == 0) begin
                PC_sel_r = 1;
                PC_inc_r = 1;
            end else begin
                PC_inc_r = 1;
            end
            Immed_r = {7'd0, IR_data[10:2]};
        end
        
        exec_psh: begin
            // Escreve Rn em RAM[SP], depois SP++
            Rn_sel_r       = IR_data[4:2];
            RAM_addr_sel_r = 1; 
            RAM_sel_r      = 2'b00;     // dado = Rn
            RAM_we_r       = 1;


        end
        
        exec_psh2: begin
            // Escreve Rn em RAM[SP], depois SP++
            SP_push_r      = 1;         // SP++ na borda do clock
        end
        
        exec_pop: begin
            RAM_addr_sel_r = 1;       // endereço = SP-1
            SP_pop_r       = 1;       // SP-- na borda do clock
        end

        // saída do exec_pop2 - lê o dado que já está disponível na RAM:
        exec_pop2: begin
            Rd_sel_r       = IR_data[10:8];
            RF_sel_r       = 2'b01;   // dado vem da RAM
            Rd_wr_r        = 1;
            RAM_addr_sel_r = 1;       // mantém endereço = SP (que já é SP-1 após decremento)
        end

        default: begin 
            // Não faz nada 
        end
    endcase
end

endmodule