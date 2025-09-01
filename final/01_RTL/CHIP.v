//----------------------------- DO NOT MODIFY THE I/O INTERFACE!! ------------------------------//
module CHIP #(                                                                                  //
    parameter BIT_W = 32                                                                        //
)(                                                                                              //
    // clock                                                                                    //
        input               i_clk,                                                              //
        input               i_rst_n,                                                            //
    // instruction memory                                                                       //
        input  [BIT_W-1:0]  i_IMEM_data,                                                        //
        output [BIT_W-1:0]  o_IMEM_addr,                                                        //
        output              o_IMEM_cen,                                                         //
    // data memory                                                                              //
        input               i_DMEM_stall,                                                       //
        input  [BIT_W-1:0]  i_DMEM_rdata,                                                       //
        output              o_DMEM_cen,                                                         //
        output              o_DMEM_wen,                                                         //
        output [BIT_W-1:0]  o_DMEM_addr,                                                        //
        output [BIT_W-1:0]  o_DMEM_wdata,                                                       //
    // finnish procedure                                                                        //
        output              o_finish,                                                           //
    // cache                                                                                    //
        input               i_cache_finish,                                                     //
        output              o_proc_finish                                                       //
);                                                                                              //
//----------------------------- DO NOT MODIFY THE I/O INTERFACE!! ------------------------------//

// ------------------------------------------------------------------------------------------------------------------------------------------------------
// Parameters
// ------------------------------------------------------------------------------------------------------------------------------------------------------

    // TODO: any declaration
    // parameter OP_AUIPC = 7'b0010111;
    // parameter OP_JAL =   7'b1101111;
    // parameter OP_JALR =  7'b1100111;
    // parameter OP_ADD =   7'b0110011;
    // parameter OP_SUB =   7'b0110011;
    // parameter OP_AND =   7'b0110011;
    // parameter OP_XOR =   7'b0110011;
    // parameter OP_ADDI =  7'b0010011;
    // parameter OP_SLTI =  7'b0010011;
    // parameter OP_SLLI =  7'b0010011;
    // parameter OP_SRAI =  7'b0010011;
    // parameter OP_LW =    7'b0000011;
    // parameter OP_SW =    7'b0100011;
    // parameter OP_MUL =   7'b0110011;
    // parameter OP_BEQ =   7'b1100011;
    // parameter OP_BGE =   7'b1100011;
    // parameter OP_BLT =   7'b1100011;
    // parameter OP_BNE =   7'b1100011;
    // parameter OP_ECALL = 7'b1110011;

// ------------------------------------------------------------------------------------------------------------------------------------------------------
// Wires and Registers
// ------------------------------------------------------------------------------------------------------------------------------------------------------
    
    // TODO: any declaration
    reg [BIT_W-1:0]     PC, next_PC;

    // instruction memory
    reg [BIT_W-1:0]     imem_data;

    // data memory
    reg                 mem_cen, mem_wen;
    reg [BIT_W-1:0]     mem_addr, mem_wdata, mem_rdata;
    reg                 mem_stall;

    // control
    wire [6:0]          opcode;
    wire                auipc_ctrl, jump_ctrl, jump_rs, branch, mem_read, mem_to_reg, 
                        mem_write, alu_src, reg_write;
    wire [2:0]          alu_op;

    // regfile
    wire [4:0]          rs1, rs2, rd;
    wire [BIT_W-1:0]    rs1_data, rs2_data, rd_data, rd_temp, rd_temp_2;
    wire [BIT_W-1:0]    rs1_data_mux, rs2_data_mux;
    
    // alu control
    wire [4:0]          control_ALU;
    wire [0:0]          mulDiv_valid;
    wire [0:0]          mulDiv_mode;
    wire [0:0]          mulDiv_ready;
    wire [31:0]         mulDiv_result;

    // alu
    wire [BIT_W-1:0]    alu_result;
    wire                alu_zero;
    wire                Bge, Bne, Blt;

    // imm_gen
    wire [BIT_W-1:0]    imm, imm_shifted;

    // pc
    wire                pc_mux_ctrl;
    wire [BIT_W-1:0]    pc_next_0, pc_next_1, pc_or_rs1, 
                        pc_jump, pc_mux_out, pc_final;

// ------------------------------------------------------------------------------------------------------------------------------------------------------
// Continuous Assignment
// ------------------------------------------------------------------------------------------------------------------------------------------------------

    // TODO: any wire assignment
    assign branch_output = alu_zero || Bge || Blt || Bne;

    // control
    assign opcode = i_IMEM_data[6:0];

    // instruction memory
    // assign o_IMEM_cen = (!i_DMEM_stall);
    assign o_IMEM_cen = (!mem_stall);

    // regfile
    assign rs1 = i_IMEM_data[19:15];
    assign rs2 = i_IMEM_data[24:20];
    assign rd  = i_IMEM_data[11:7];
    assign o_IMEM_addr = PC;

    // data memory
    assign o_DMEM_cen = mem_cen;
    assign o_DMEM_wen = mem_wen;
    assign o_DMEM_addr = mem_addr;
    assign o_DMEM_wdata = mem_wdata;
    
    // Ecall (procedure finish)
    assign o_finish = (control_ALU == 8);
// ------------------------------------------------------------------------------------------------------------------------------------------------------
// Submoddules
// ------------------------------------------------------------------------------------------------------------------------------------------------------

    // TODO: Reg_file wire connection

    // core units
    Reg_file reg0(               
        .i_clk      (i_clk),             
        .i_rst_n    (i_rst_n),         
        .wen        (reg_write),      
        .rs1        (rs1),                
        .rs2        (rs2),                
        .rd         (rd),                 
        .wdata      (rd_data),             
        .rdata1     (rs1_data),           
        .rdata2     (rs2_data)
    );

    Control control(
        .i_opcode       (opcode),
        .o_auipc        (auipc_ctrl),
        .o_jump_ctrl    (jump_ctrl),
        .o_jump_rs      (jump_rs),
        .o_branch       (branch),
        .o_mem_read     (mem_read),
        .o_mem_to_reg   (mem_to_reg),
        .o_alu_op       (alu_op),
        .o_mem_write    (mem_write),
        .o_alu_src      (alu_src),
        .o_reg_write    (reg_write)
    );

    ALU alu(
        .in_a           (rs1_data_mux),
        .in_b           (rs2_data_mux),
        .i_alu_ctrl     (control_ALU),
        .o_result       (alu_result),
        .o_zero         (alu_zero),
        .Bge            (Bge),
        .Bne            (Bne),
        .Blt            (Blt)
    );

    ALU_Control alu_ctrl(
        .i_alu_op       (alu_op),
        .i_inst         (i_IMEM_data),
        .mulDiv_valid   (mulDiv_valid),
        .mulDiv_mode    (mulDiv_mode),
        .o_alu_ctrl     (control_ALU)
    );

    Imm_Gen imm_gen(
        .i_inst     (i_IMEM_data),
        .o_imm      (imm)
    );

    // pc related
    Adder pc_add4(
        .i_a    (PC),
        .i_b    (32'h4),
        .o_sum  (pc_next_0)
    );

    Shift shift_left1(
        .i_a    (imm),
        .o_out  (imm_shifted)
    );

    Adder pc_add_imm(
        .i_a    (PC),
        .i_b    (imm_shifted),
        .o_sum  (pc_next_1)
    );

    Mux pc_mux(
        .i_a    (pc_next_0),
        .i_b    (pc_next_1),
        .i_ctrl (pc_mux_ctrl),
        .o_out  (pc_mux_out)
    );

    Mux rs1_pc_mux(
        .i_a    (PC),
        .i_b    (rs1_data),
        .i_ctrl (jump_rs),
        .o_out  (pc_or_rs1)
    );

    Adder pc_add_jump(
        .i_a    (pc_or_rs1),
        .i_b    (imm),
        .o_sum  (pc_jump)
    );

    Mux pc_mux_jump(
        .i_a    (pc_mux_out),
        .i_b    (pc_jump),
        .i_ctrl (jump_ctrl),
        .o_out  (pc_final)
    );
    
    // others
    Mux reg_mux(
        .i_a    (rs2_data),
        .i_b    (imm),
        .i_ctrl (alu_src),
        .o_out  (rs2_data_mux)
    );
    
    Mux mem_mux(
        .i_a    (alu_result),
        .i_b    (i_DMEM_rdata),
        .i_ctrl (mem_to_reg),
        .o_out  (rd_temp)
    );

    Mux mem_mux_jump(
        .i_a    (rd_temp),
        .i_b    (pc_next_0),
        .i_ctrl (jump_ctrl),
        .o_out  (rd_temp_2)
    );

    Mux mem_mux_mul(
        .i_a(rd_temp_2),
        .i_b(mulDiv_result),
        .i_ctrl(mulDiv_valid),
        .o_out(rd_data)
    );

    Mux auipc_mux(
        .i_a    (rs1_data),
        .i_b    (PC),
        .i_ctrl (auipc_ctrl),
        .o_out  (rs1_data_mux)
    );

    AND branch_and(
        .i_a    (branch),
        .i_b    (branch_output),
        .o_out  (pc_mux_ctrl)
    );

    
    MULDIV_unit mul_div(
        .i_clk      (i_clk),             
        .i_rst_n    (i_rst_n),
        .i_valid    (mulDiv_valid),
        .i_inst     (mulDiv_mode),
        .i_a        (rs1_data),
        .i_b        (rs2_data_mux),
        .o_data     (mulDiv_result),
        .o_done     (mulDiv_ready)
    );

// ------------------------------------------------------------------------------------------------------------------------------------------------------
// Always Blocks
// ------------------------------------------------------------------------------------------------------------------------------------------------------
    
    // Todo: any combinational/sequential circuit
    always @(*) begin
        next_PC = pc_final;
    end

    // mem
    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            imem_data <= i_IMEM_data;
            mem_cen <= 0;
            mem_wen <= 0;
            mem_addr <= 0;
            mem_wdata <= 0;
            mem_rdata <= 0;
            mem_stall <= 0;
        end
        else begin
            mem_rdata <= i_DMEM_rdata;
            mem_stall <= i_DMEM_stall;
            
            if (i_DMEM_stall) begin
                imem_data <= imem_data;
                mem_cen <= 0;
                mem_wen <= 0;
                mem_addr <= mem_addr;
                mem_wdata <= mem_wdata;
            end
            else begin
                imem_data <= i_IMEM_data;
                mem_addr <= alu_result;
                mem_wdata <= rs2_data;
                if (!i_DMEM_stall && mem_stall) begin
                    mem_cen <= 0;
                    mem_wen <= 0;
                end
                else begin
                    mem_cen <= mem_read | mem_write;
                    mem_wen <= mem_write;
                end
            end
        end
    end

    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            PC <= 32'h00010000; // Do not modify this value!!!
        end
        else begin
            if (mem_read || mem_write) begin
                PC <= PC;
            end
            else if(mulDiv_valid == 1 && mulDiv_ready == 0) begin
                PC <= PC;
            end
            else begin
                PC <= next_PC;
            end
        end
    end

    always @(negedge i_DMEM_stall) begin
        PC <= next_PC;
    end
endmodule

module Reg_file(i_clk, i_rst_n, wen, rs1, rs2, rd, wdata, rdata1, rdata2);
   
    parameter BITS = 32;
    parameter word_depth = 32;
    parameter addr_width = 5; // 2^addr_width >= word_depth
    
    input i_clk, i_rst_n, wen; // wen: 0:read | 1:write
    input [BITS-1:0] wdata;
    input [addr_width-1:0] rs1, rs2, rd;

    output [BITS-1:0] rdata1, rdata2;

    reg [BITS-1:0] mem [0:word_depth-1];
    reg [BITS-1:0] mem_nxt [0:word_depth-1];

    integer i;

    assign rdata1 = mem[rs1];
    assign rdata2 = mem[rs2];

    always @(*) begin
        for (i=0; i<word_depth; i=i+1)
            mem_nxt[i] = (wen && (rd == i)) ? wdata : mem[i];
    end

    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            mem[0] <= 0;
            for (i=1; i<word_depth; i=i+1) begin
                case(i)
                    32'd2: mem[i] <= 32'hbffffff0;
                    32'd3: mem[i] <= 32'h10008000;
                    default: mem[i] <= 32'h0;
                endcase
            end
        end
        else begin
            mem[0] <= 0;
            for (i=1; i<word_depth; i=i+1)
                mem[i] <= mem_nxt[i];
        end       
    end
endmodule

module Control(
    input  [6:0]    i_opcode, 
    output          o_auipc, 
    output          o_jump_ctrl,
    output          o_jump_rs,
    output          o_branch, 
    output          o_mem_read, 
    output          o_mem_to_reg, 
    output [2:0]    o_alu_op, 
    output          o_mem_write, 
    output          o_alu_src, 
    output          o_reg_write
);
    parameter OP_AUIPC = 7'b0010111;
    parameter OP_JAL =   7'b1101111;
    parameter OP_JALR =  7'b1100111;
    parameter OP_ADD =   7'b0110011;
    parameter OP_SUB =   7'b0110011;
    parameter OP_AND =   7'b0110011;
    parameter OP_XOR =   7'b0110011;
    parameter OP_ADDI =  7'b0010011;
    parameter OP_SLTI =  7'b0010011;
    parameter OP_SLLI =  7'b0010011;
    parameter OP_SRAI =  7'b0010011;
    parameter OP_LW =    7'b0000011;
    parameter OP_SW =    7'b0100011;
    parameter OP_MUL =   7'b0110011;
    parameter OP_BEQ =   7'b1100011;
    parameter OP_BGE =   7'b1100011;
    parameter OP_BLT =   7'b1100011;
    parameter OP_BNE =   7'b1100011;
    parameter OP_ECALL = 7'b1110011;

    reg o_auipc_tmp, o_jump_ctrl_tmp, o_jump_rs_tmp, o_branch_tmp, 
        o_mem_read_tmp, o_mem_to_reg_tmp, o_mem_write_tmp, 
        o_alu_src_tmp, o_reg_write_tmp;
    reg [2:0] o_alu_op_tmp;

    assign o_auipc = o_auipc_tmp;
    assign o_jump_ctrl = o_jump_ctrl_tmp;
    assign o_jump_rs = o_jump_rs_tmp;
    assign o_branch = o_branch_tmp;
    assign o_mem_read = o_mem_read_tmp;
    assign o_mem_to_reg = o_mem_to_reg_tmp;
    assign o_mem_write = o_mem_write_tmp;
    assign o_alu_src = o_alu_src_tmp;
    assign o_reg_write = o_reg_write_tmp;
    assign o_alu_op = o_alu_op_tmp;

    always @(i_opcode) begin // TODO: modify the value if necessary
        o_auipc_tmp = (i_opcode == OP_AUIPC);
        o_jump_ctrl_tmp = (i_opcode == OP_JAL) || (i_opcode == OP_JALR);
        o_jump_rs_tmp = (i_opcode == OP_JALR);
        o_branch_tmp = (i_opcode == OP_BEQ) || (i_opcode == OP_BGE) || (i_opcode == OP_BLT) || (i_opcode == OP_BNE);
        o_mem_read_tmp = (i_opcode == OP_LW);
        o_mem_to_reg_tmp = (i_opcode == OP_LW);
        o_mem_write_tmp = (i_opcode == OP_SW);
        o_alu_src_tmp = (i_opcode == OP_AUIPC) || (i_opcode == OP_JAL) || (i_opcode == OP_JALR) || 
                        (i_opcode == OP_ADDI) || (i_opcode == OP_SLTI) || (i_opcode == OP_SLLI) || 
                        (i_opcode == OP_SRAI) || (i_opcode == OP_LW) || (i_opcode == OP_SW);
        o_reg_write_tmp = (i_opcode == OP_AUIPC) || (i_opcode == OP_JAL) || (i_opcode == OP_JALR) ||
                        (i_opcode == OP_ADDI) || (i_opcode == OP_SLTI) || (i_opcode == OP_SLLI) || 
                        (i_opcode == OP_SRAI) || (i_opcode == OP_LW) ||
                        (i_opcode == OP_ADD) || (i_opcode == OP_SUB) || (i_opcode == OP_AND) || 
                        (i_opcode == OP_XOR) || (i_opcode == OP_MUL);
        case(i_opcode)
            OP_ADDI:    o_alu_op_tmp = 3'b100;
            OP_SLTI:    o_alu_op_tmp = 3'b100;
            OP_SLLI:    o_alu_op_tmp = 3'b100;
            OP_SRAI:    o_alu_op_tmp = 3'b100;
            OP_ECALL:   o_alu_op_tmp = 3'b100;

            OP_BEQ:     o_alu_op_tmp = 3'b101;
            OP_BGE:     o_alu_op_tmp = 3'b101;
            OP_BLT:     o_alu_op_tmp = 3'b101;
            OP_BNE:     o_alu_op_tmp = 3'b101;

            OP_ADD:     o_alu_op_tmp = 3'b110;
            OP_SUB:     o_alu_op_tmp = 3'b110;
            OP_AND:     o_alu_op_tmp = 3'b110;
            OP_XOR:     o_alu_op_tmp = 3'b110;

            OP_AUIPC:   o_alu_op_tmp = 3'b111;

            OP_LW:      o_alu_op_tmp = 3'b010;   // the following value are undefined
            OP_SW:      o_alu_op_tmp = 3'b011;
            OP_MUL:     o_alu_op_tmp = 3'b110;
            OP_JAL:     o_alu_op_tmp = 3'b000;
            OP_JALR:    o_alu_op_tmp = 3'b001;
            default:    o_alu_op_tmp = 3'b000;
        endcase
    end
endmodule

module Imm_Gen(i_inst, o_imm);
    input [31:0]    i_inst;
    output [31:0]   o_imm;
    
    parameter OP_AUIPC = 7'b0010111;
    parameter OP_JAL =   7'b1101111;
    parameter OP_JALR =  7'b1100111;
    parameter OP_ADDI_SLTI_SLLI_SRAI = 7'b0010011;
    // parameter OP_SLTI =  7'b0010011;
    // parameter OP_SLLI =  7'b0010011;
    // parameter OP_SRAI =  7'b0010011;
    parameter OP_LW =    7'b0000011;
    parameter OP_SW =    7'b0100011;
    parameter OP_BEQ =   7'b1100011;
    parameter OP_BGE =   7'b1100011;
    parameter OP_BLT =   7'b1100011;
    parameter OP_BNE =   7'b1100011;
    parameter OP_ECALL = 7'b1110011;

    parameter func3_ADDI = 3'b000;
    parameter func3_SLTI = 3'b010;
    parameter func3_SLLI = 3'b001;
    parameter func3_SRAI = 3'b101;

    reg [6:0]       opcode;
    reg [2:0]       func3;
    reg [31:0]      o_imm_tmp;
    assign o_imm = o_imm_tmp;

    always @(i_inst) begin
        opcode = i_inst[6:0];
        func3 = i_inst[14:12];
        case(opcode)
            OP_AUIPC: o_imm_tmp = {i_inst[31:12], 12'b0};
            OP_JAL:   o_imm_tmp = {{11{i_inst[31]}}, i_inst[31], i_inst[19:12], i_inst[20], i_inst[30:21], 1'b0};
            OP_JALR:  o_imm_tmp = {{20{i_inst[31]}}, i_inst[31:20]};
            OP_ADDI_SLTI_SLLI_SRAI: begin
                case(func3)
                    func3_ADDI: o_imm_tmp = {{20{i_inst[31]}}, i_inst[31:20]};
                    func3_SLTI: o_imm_tmp = {{20{i_inst[31]}}, i_inst[31:20]};
                    func3_SLLI: o_imm_tmp = {27'b0, i_inst[24:20]};
                    func3_SRAI: o_imm_tmp = {27'b0, i_inst[24:20]};
                    default: o_imm_tmp = {32{1'b0}};
                endcase
            end
            // OP_ADDI:  o_imm_tmp = {{20{i_inst[31]}}, i_inst[31:20]};
            // OP_SLTI:  o_imm_tmp = {{20{i_inst[31]}}, i_inst[31:20]};
            // OP_SLLI:  o_imm_tmp = {27'b0, i_inst[24:20]};
            // OP_SRAI:  o_imm_tmp = {27'b0, i_inst[24:20]};
            OP_LW:    o_imm_tmp = {{20{i_inst[31]}}, i_inst[31:20]};
            OP_SW:    o_imm_tmp = {{20{i_inst[31]}}, i_inst[31:25], i_inst[11:7]};
            OP_BEQ:   o_imm_tmp = {{20{i_inst[31]}}, i_inst[31], i_inst[7], i_inst[30:25], i_inst[11:8]}; 
            OP_BGE:   o_imm_tmp = {{20{i_inst[31]}}, i_inst[31], i_inst[7], i_inst[30:25], i_inst[11:8]};
            OP_BLT:   o_imm_tmp = {{20{i_inst[31]}}, i_inst[31], i_inst[7], i_inst[30:25], i_inst[11:8]};
            OP_BNE:   o_imm_tmp = {{20{i_inst[31]}}, i_inst[31], i_inst[7], i_inst[30:25], i_inst[11:8]};
            default:  o_imm_tmp = {32{1'b0}};
        endcase
    end
endmodule

module Adder(i_a, i_b, o_sum);
    input [31:0]   i_a, i_b;
    output [31:0]  o_sum;

    assign o_sum = i_a + i_b;
endmodule

module Mux(i_a, i_b, i_ctrl, o_out);
    input [31:0]    i_a, i_b;
    input           i_ctrl;
    output [31:0]   o_out;

    assign o_out = i_ctrl ? i_b : i_a;
endmodule

module AND(i_a, i_b, o_out);
    input i_a, i_b;
    output o_out;

    assign o_out = i_a & i_b;
endmodule

module Shift(i_a, o_out);
    input [31:0]    i_a;
    output [31:0]   o_out;

    assign o_out[31:1] = i_a[30:0];
    assign o_out[0] = 1'b0;
endmodule

module ALU (in_a, in_b, i_alu_ctrl, o_result, o_zero, Bge, Bne, Blt);

    input  [31:0] in_a, in_b;
    input  [ 4:0] i_alu_ctrl;
    output [31:0] o_result;
    output o_zero, Bge, Bne, Blt;

    reg    [31:0] alu_out; 
    assign o_result = alu_out;
    assign o_zero = ((alu_out == 0) ? 1'b1 : 1'b0 ) && ( i_alu_ctrl==4 );                 // beq
    assign Bge = (($signed(in_a) >= $signed(in_b)) ? 1'b1 : 1'b0 ) && ( i_alu_ctrl==5 );  // bge
    assign Bne = ((in_a != in_b) ? 1'b1 : 1'b0) && (i_alu_ctrl == 9);                     // bne
    assign Blt = (($signed(in_a) < $signed(in_b)) ? 1'b1 : 1'b0) && (i_alu_ctrl == 10);   // blt

    always @(*) begin
        case (i_alu_ctrl)
            0 : alu_out = in_a & in_b;
            1 : alu_out = in_a | in_b;
            2 : alu_out = in_a ^ in_b;
            3 : alu_out = in_a + in_b;
            4 : alu_out = in_a - in_b;
            5 : alu_out = (in_a < in_b) ? 32'h1 : 32'h0;
            6 : alu_out = in_a << in_b;
            7 : alu_out = $signed(in_a) >> in_b;
            8 : alu_out = 32'h1; // ecall
            9 : alu_out = (in_a != in_b) ? 32'h1 : 32'h0; // bne,
            10: alu_out = ($signed(in_a) < $signed(in_b)) ? 32'h1 : 32'h0; // blt
            default: alu_out = in_a;
        endcase
    end

endmodule

module ALU_Control (i_alu_op, i_inst, mulDiv_valid, mulDiv_mode, o_alu_ctrl);

    input  [ 2:0] i_alu_op;
    input  [31:0] i_inst;
    output [ 4:0] o_alu_ctrl;
    output mulDiv_valid, mulDiv_mode;

    // I-type instruction
    parameter I_func_mask = 32'b00000000000000000111000001111111;
    // parameter I_func_mask = 32'b11111110000000000111000001111111;
    parameter inst_ADDI   = 32'b00000000000000000000000000010011;
    parameter inst_SLTI   = 32'b00000000000000000010000000010011;
    parameter inst_SLLI   = 32'b00000000000000000001000000010011;
    // parameter inst_SRAI   = 32'b01000000000000000101000000010011;
    parameter inst_SRAI   = 32'b00000000000000000101000000010011;
    parameter inst_ECALL  = 32'b00000000000000000000000001110011;

    // R-type instruction
    parameter R_func_mask = 32'b11111110000000000111000001111111;
    parameter inst_ADD    = 32'b00000000000000000000000000110011;
    parameter inst_SUB    = 32'b01000000000000000000000000110011;
    parameter inst_SLT    = 32'b00000000000000000010000000110011;
    parameter inst_XOR    = 32'b00000000000000000100000000110011;
    parameter inst_OR     = 32'b00000000000000000110000000110011;
    parameter inst_AND    = 32'b00000000000000000111000000110011;
    parameter inst_MUL    = 32'b00000010000000000000000000110011;
    parameter inst_DIV    = 32'b00000010000000000100000000110011;

    reg   [ 4:0] ctrl;
    reg   [ 0:0] valid;
    reg   [ 0:0] mode; 

    assign o_alu_ctrl = ctrl;
    assign mulDiv_valid = valid;
    assign mulDiv_mode = mode;

    always @(*) begin

        // initialize
        valid = 0;
        mode = 0;

        case(i_alu_op)
            3'b000 : ctrl = 3; // JAL
            3'b001 : ctrl = 3; // JALR
            3'b010 : ctrl = 3; // LW
            3'b011 : ctrl = 3; // SW
            3'b100 : begin // I type
                case(i_inst & I_func_mask)
                    inst_ADDI: ctrl = 3;  // ADDI
                    inst_SLTI: ctrl = 5;  // SLTI
                    inst_SLLI: ctrl = 6;  // SLLI
                    inst_SRAI: ctrl = 7;  // SRAI
                    inst_ECALL:ctrl = 8;  // ECALL
                    default  : ctrl = 15; // should not happen
                endcase
            end
            3'b101 : begin
                case(i_inst[14:12])
                    3'b000: ctrl = 4; // BEQ
                    3'b101: ctrl = 5; // BGE
                    3'b001: ctrl = 9; // BNE
                    3'b100: ctrl = 10;// BLT
                    default: ctrl = 15; // should not happen
                endcase
            end
            3'b110 : begin // R-type
                case(i_inst & R_func_mask)
                    inst_AND: ctrl = 0; // AND
                    inst_OR : ctrl = 1; // OR
                    inst_XOR: ctrl = 2; // XOR
                    inst_ADD: ctrl = 3; // ADD
                    inst_SUB: ctrl = 4; // SUB
                    inst_SLT: ctrl = 5; // SLT
                    inst_MUL: begin
                        ctrl = 15;
                        valid = 1;
                        mode  = 0;
                    end
                    inst_DIV: begin
                        ctrl = 15;
                        valid = 1;
                        mode  = 1;
                    end
                    default: ctrl = 15; // should not happen
                endcase
            end
            3'b111 : ctrl = 3;  // AUIPC
            default: ctrl = 15; // should not happen
        endcase 
    end
    
endmodule

module MULDIV_unit(i_clk, i_rst_n, i_valid, i_inst, i_a, i_b, o_done, o_data);
    // Todo: HW2
    input             i_clk, i_rst_n; // reset
    input             i_valid; // input valid signal
    input  [31 : 0]   i_a;     // input operand A
    input  [31 : 0]   i_b;     // input operand B
    input             i_inst;  // instruction

    output [31 : 0]   o_data;  // output value
    output            o_done;  // output valid signal

    // FSM based on operation modes
    parameter S_IDLE = 4'd0;
    parameter S_MUL  = 4'd1;
    parameter S_OUT  = 4'd2;
    // Wires & Regs
    // state
    reg  [ 2:0] state, state_nxt;
    reg  [ 4:0] counter, counter_nxt;
    reg  [63:0] shreg, shreg_nxt;
    reg  [31:0] alu_in, alu_in_nxt;
    reg  [32:0] alu_out;

    // Wire assignments
    // Output control: Relate output port “out” to shift register when ready
    // Output is default wire-typed, so we can use it directly.
    assign o_done = (state == S_OUT) ? 1 : 0;
    assign o_data = (state == S_OUT) ? shreg[31:0] : 32'b0;

    // Combinational always block
    // Next-state logic of state machine
    always @(*) begin
        case(state)
            S_IDLE: begin
                if (i_valid == 1'b1) begin
                    if (i_inst == 0) begin
                        state_nxt = S_MUL;
                    end else begin
                        state_nxt = S_IDLE;
                    end
                end else begin
                    state_nxt = S_IDLE;
                end
            end
            S_MUL : begin
                if (counter == 31) begin
                    state_nxt = S_OUT;
                end else begin
                    state_nxt = S_MUL;
                end
            end
            S_OUT : state_nxt = S_IDLE;
            default : state_nxt = S_IDLE;
        endcase
    end

    // Counter
    // Counter counts from 0 to 31 when the state is MUL or DIV. Otherwise, keep it zero
    always @(*) begin
        if (state == S_MUL) begin
            counter_nxt = counter + 1;
        end else begin
            counter_nxt = 0;
        end
    end

    // ALU input
    always @(*) begin
        case(state)
            S_IDLE: begin
                if (i_valid) alu_in_nxt = i_b;
                else       alu_in_nxt = 0;
            end
            S_OUT : alu_in_nxt = 0;
            default: alu_in_nxt = alu_in;
        endcase
    end

    // ALU output
    // MUL: addition with the high 32 bits of shreg
    // DIV: subtraction to the high 32 bits of shreg
    always @(*) begin
        case(state)
            S_MUL: begin
                if (shreg[0]) alu_out = {1'b0, (shreg >> 32)} + {1'b0, alu_in};
                else alu_out = {1'b0, (shreg >> 32)};
            end
            default: alu_out = 32'b0;
        endcase
    end
    
    // Shift register
    // Load data to the low 32 bits when the state is IDLE and valid = 1
    // Multiplication: update data and right shift; Division: update data and left shift
    always @(*) begin
        case(state)
            S_IDLE: begin
                if (i_valid) begin
                    if (i_inst == 1) shreg_nxt = {32'b0, i_a} << 1;
                    else shreg_nxt = {32'b0, i_a};
                end else begin
                    shreg_nxt = 64'b0;
                end
            end
            S_MUL: begin
                shreg_nxt = {alu_out[31:0], shreg[31:0]} >> 1;
                shreg_nxt[63] = alu_out[32];
            end
            default: shreg_nxt = shreg;
        endcase
    end

    // Sequential always block
    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            state <= S_IDLE;
            counter <= 0;
        end
        else begin
            state <= state_nxt;
            alu_in <= alu_in_nxt;
            counter <= counter_nxt;
            shreg <= shreg_nxt;
        end
    end

endmodule

module Cache#(
        parameter BIT_W = 32,
        parameter ADDR_W = 32
    )(
        input i_clk,
        input i_rst_n,
        // processor interface
            input i_proc_cen,
            input i_proc_wen,
            input [ADDR_W-1:0] i_proc_addr,
            input [BIT_W-1:0]  i_proc_wdata,
            output [BIT_W-1:0] o_proc_rdata,
            output o_proc_stall,
            input i_proc_finish,
            output o_cache_finish,
        // memory interface
            output o_mem_cen,
            output o_mem_wen,
            output [ADDR_W-1:0] o_mem_addr,
            output [BIT_W*4-1:0]  o_mem_wdata,
            input [BIT_W*4-1:0] i_mem_rdata,
            input i_mem_stall,
            output o_cache_available,
        // others
        input  [ADDR_W-1: 0] i_offset
    );

    assign o_cache_available = 0; // change this value to 1 if the cache is implemented

    //------------------------------------------//
    //          default connection              //
    assign o_mem_cen = i_proc_cen;              //
    assign o_mem_wen = i_proc_wen;              //
    assign o_mem_addr = i_proc_addr;            //
    assign o_mem_wdata = i_proc_wdata;          //
    assign o_proc_rdata = i_mem_rdata[0+:BIT_W];//
    assign o_proc_stall = i_mem_stall;          //
    //------------------------------------------//

    // Todo: BONUS

endmodule