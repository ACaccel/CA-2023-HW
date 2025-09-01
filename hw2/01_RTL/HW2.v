module ALU #(
    parameter DATA_W = 32
)
(
    input                       i_clk,   // clock
    input                       i_rst_n, // reset

    input                       i_valid, // input valid signal
    input [DATA_W - 1 : 0]      i_A,     // input operand A
    input [DATA_W - 1 : 0]      i_B,     // input operand B
    input [         2 : 0]      i_inst,  // instruction

    output [2*DATA_W - 1 : 0]   o_data,  // output value
    output                      o_done   // output valid signal
);
// Do not Modify the above part !!!

// Parameters
    // ======== choose your FSM style ==========
    // 2. FSM based on operation modes
    parameter S_IDLE = 4'd0;
    parameter S_ADD  = 4'd1;
    parameter S_SUB  = 4'd2;
    parameter S_AND  = 4'd3;
    parameter S_OR   = 4'd4;
    parameter S_SLT  = 4'd5;
    parameter S_SRA  = 4'd6;
    parameter S_MUL  = 4'd7;
    parameter S_DIV  = 4'd8;
    parameter S_OUT  = 4'd9;

// Wires & Regs
    // Todo
    reg  [         3: 0]    state, state_nxt;
    reg  [  DATA_W-1: 0]    operand_a, operand_a_nxt;
    reg  [  DATA_W-1: 0]    operand_b, operand_b_nxt;
    reg  [         2: 0]    inst, inst_nxt;
    reg  [2*DATA_W-1: 0]    o_reg_data;
    reg                     o_reg_done;

    reg  [5:0]              counter;
	reg  [2*DATA_W     : 0] o_output;

// Wire Assignments
    // Todo
    assign o_done = o_reg_done;
    assign o_data = o_reg_data;
    
// Always Combination
    // load input
    always @(*) begin
        if (i_valid) begin
            operand_a_nxt = i_A;
            operand_b_nxt = i_B;
            inst_nxt      = i_inst;
        end
        else begin
            operand_a_nxt = operand_a;
            operand_b_nxt = operand_b;
            inst_nxt      = inst;
        end
    end
    // Todo: FSM
    always @(*) begin
        case(state)
            S_IDLE  :
                begin
                    if(!i_valid) begin
                        state_nxt = S_IDLE ;
                    end
                    else begin
                        state_nxt = i_inst + 1'b1;
                    end
                end
            S_ADD, S_SUB, S_AND, S_OR, S_SLT, S_SRA: 
                begin
                    state_nxt = S_OUT;
                end
            S_MUL   :
                begin
                    if(counter != 5'd31) begin
                        state_nxt = S_MUL;
                    end
                    else begin
                        state_nxt = S_OUT;
                    end
                end
            S_DIV   :
                begin
                    if(counter != 5'd31) begin
                        state_nxt = S_DIV;
                    end
                    else begin	
                        state_nxt = S_OUT;
                    end
                end
            S_OUT   :
                begin
                    if(o_done)	
                        state_nxt = S_IDLE;
                    else 
                        state_nxt = S_OUT;
                end
            default : state_nxt = state;
        endcase
    end

    // Todo: Counter
    always @(posedge i_clk) begin
        if(state == S_MUL || state == S_DIV) begin
            counter = counter + 1;
        end
        else begin
            counter = 0;
        end
	end

    // Todo: ALU output
    always @(posedge i_clk) begin
		case(state)
			S_ADD  :
				begin
					if($signed(operand_a) > 0 && $signed(operand_b) > 0 && ($signed(operand_a) + $signed(operand_b)) < 0) begin
                        //overflow
                        o_output = {{33{1'b0}}, 32'h7FFF_FFFF};
					end
					else if($signed(operand_a) < 0 && $signed(operand_b) < 0 && ($signed(operand_a) + $signed(operand_b)) > 0) begin
                        //overflow
                        o_output = {{33{1'b0}}, 32'h8000_0000};
					end
					else begin
					    o_output = {{33{1'b0}}, $signed(operand_a) + $signed(operand_b)};
					end
				end
			S_SUB  :
				begin
					if($signed(operand_a) > 0 && $signed(operand_b) < 0 && ($signed(operand_a) - $signed(operand_b)) <0) begin
                        //overflow
                        o_output = {{33{1'b0}}, 32'h7FFF_FFFF};
					end
					else if($signed(operand_a) < 0 && $signed(operand_b) > 0 && ($signed(operand_a) - $signed(operand_b)) > 0) begin
                        //overflow
                        o_output = {{33{1'b0}}, 32'h8000_0000};
					end
					else begin
                        o_output = {{33{1'b0}}, $signed(operand_a) - $signed(operand_b)};
					end	
				end
			S_AND  :
				begin
					o_output = {{33{1'b0}}, operand_a & operand_b};
				end
			S_OR   :
				begin
					o_output = {{33{1'b0}}, operand_a | operand_b};
				end
			S_SLT  :
				begin
                    if($signed(operand_a) > $signed(operand_b) )begin
						o_output = 0;
					end
					else begin
						o_output = 1;
					end
				end
			S_SRA  :
				begin
					o_output = {{33{1'b0}}, $signed(operand_a) >>> $signed(operand_b)};
				end
			S_MUL  :
				begin
                    if(o_output[0] == 0) begin
                        o_output = o_output + 1'b0;
                        o_output = o_output >> 1'b1;
                    end
                    else begin
                        o_output = o_output + {operand_b, {32{1'b0}}};
                        o_output = o_output >> 1'b1;
                    end
				end
			S_DIV  :
				begin
					o_output = o_output << 1'b1;
					if(o_output >= {operand_b, {32{1'b0}}}) begin
						
						o_output = o_output - {operand_b, {32{1'b0}}};
						o_output[0] = 1'b1;  
						o_output[64] = 1'b0;
					end
					else begin
						o_output = o_output + 1'b0;
						o_output[64] = 1'b0;
					end
				end
            default : o_output = 0;
		endcase
	end

    // Todo: output valid signal
    always @(*) begin
        if (state == S_OUT) begin
            o_reg_done = 1'b1;
            o_reg_data = o_output[2 * DATA_W - 1:0];
        end
        else begin
            o_reg_done = 1'b0;
            o_reg_data = o_output[2 * DATA_W - 1:0];
        end
    end

    // Todo: Sequential always block
    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            state       <= S_IDLE;
            operand_a   <= 0;
            operand_b   <= 0;
            inst        <= 0;
        end
        else begin
            state       <= state_nxt;
            operand_a   <= operand_a_nxt;
            operand_b   <= operand_b_nxt;
            inst        <= inst_nxt;
        end
    end

endmodule

// source 00_license.f
// source 01_run.f
// dv -no_gui
// read_verilog HW2.v
// exit