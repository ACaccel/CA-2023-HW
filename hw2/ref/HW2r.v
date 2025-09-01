module ALU #(
    parameter DATA_W = 32
)
(
    input                       i_clk,
    input                       i_rst_n,

    input                       i_valid,
    input [DATA_W - 1 : 0]      i_A,
    input [DATA_W - 1 : 0]      i_B,
    input [         2 : 0]      i_inst,

    output [2*DATA_W - 1 : 0]   o_data,
    output                      o_done
);
// Do not Modify the above part !!!

// Parameters
    // Definition of states
    parameter S_IDLE = 4'd0;
    parameter S_ADD = 4'd1;
    parameter S_SUB = 4'd2;
    parameter S_AND = 4'd3;
    parameter S_OR  = 4'd4;
    parameter S_SLT = 4'd5;
    parameter S_SRA = 4'd6;
    parameter S_MUL = 4'd7;
    parameter S_DIV = 4'd8;
    parameter S_OUT = 4'd9;

// Wires & Regs
    // Todo
    reg  [3:0] state, next_state;
	reg  [5:0] counter;
	reg signed [DATA_W - 1 : 0] a_s;
	reg signed [DATA_W - 1 : 0] b_s;
	reg  [DATA_W - 1 : 0] a;
	reg  [DATA_W - 1 : 0] b;
	reg  [DATA_W - 1 : 0] alu_in;
	reg  [DATA_W - 1 : 0] alu_in_nxt;
	reg signed [DATA_W -1  : 0] sum_ab;
	reg signed [DATA_W -1  : 0] diff_ab;
	reg  [DATA_W - 1 : 0] and_ab;
	reg  [DATA_W - 1 : 0] or_ab;
	reg  sra_ab_top;
	reg signed [DATA_W - 1 : 0] sra_ab;
	reg  [2*DATA_W     : 0] o_ab;
	reg signed [2*DATA_W     : 0] os_ab ;
	reg  [2*DATA_W - 1 : 0] multiplier;
	reg  [2*DATA_W - 1 : 0] divisor_ab;
	reg  [2*DATA_W - 1 : 0] dividend_ab;
	reg  [2*DATA_W - 1 : 0] odiv_ab;
	

// Wire Assignments
    // Todo
	assign o_done = state[3] & (~state[2]) & (~state[1]) & state[0];

/*	if(state==S_ADD ||state==S_SUB || state==S_SLT ||state==S_SRA) begin
    assign o_data = os_ab[2*DATA_W-1:0];
	end
	if(state==S_AND ||state==S_OR  || state==S_MUL ||state==S_DIV) begin 
	assign o_data = o_ab[2*DATA_W-1:0];
	end
*/
	assign o_data = o_ab[2*DATA_W-1:0];
	
// Always Combination
    // Todo: FSM
        always @(*) begin
            case(state)
                S_IDLE  :
					begin
						if(!i_valid) begin
							next_state = S_IDLE ;
						end
						
						else begin
							next_state = i_inst+1'b1;
							
						end
					end
                S_ADD   : 
					begin
						next_state = S_OUT;
					end
					
                S_SUB   :
					begin
						next_state = S_OUT;										
					end
					
                S_AND   :
					begin
						next_state = S_OUT;
					end
                S_OR    :
					begin
						next_state = S_OUT;
					end
                S_SLT   :
					begin
						next_state = S_OUT;
					end
                S_SRA   :
					begin
						next_state = S_OUT;
					end
                S_MUL   :
					begin
					if(counter!=5'd31) begin
						next_state = S_MUL;
					end
					else begin
						next_state = S_OUT;
					end
					
					end
                S_DIV   :
					begin
					if(counter!=5'd31) begin
						next_state = S_DIV;
					end
					else begin	
						next_state = S_OUT;
					end
					
					end
                S_OUT   :
					begin
					
					if(o_done)	
						next_state = S_IDLE;
					else 
						next_state = S_OUT;
					end
                default : next_state = state;
            endcase
        end
    // Todo: Counter
	always @(posedge i_clk  ) begin
		if(state == S_IDLE) begin
			counter = 0;
		end
		
		else if(state == S_MUL || state == S_DIV) begin
			counter = counter + 1;
		end
		else begin
			counter = 0;
		end
	end
    // Todo: ALU output
    always @(posedge i_clk  ) begin
		case(state)
			S_IDLE :
				begin
					o_ab = {{33{1'b0}},i_A};
					a_s = i_A;
                    b_s = i_B;
				end
			S_ADD  :
				begin
					sum_ab = a_s + b_s;
					if(a_s > 0 && b_s > 0 && sum_ab<0) begin
					//overflow
					o_ab = {{33{1'b0}} , 32'h7FFF_FFFF};
					end
					else if(a_s < 0 && b_s < 0 && sum_ab > 0) begin
					//overflow
					o_ab = {{33{1'b0}},32'h8000_0000};
					
					end
					else begin
					os_ab ={{33{1'b0}},a_s + b_s} ;
					o_ab = os_ab;
					end
				end
			S_SUB  :
				begin
					diff_ab = a_s - b_s;
					if(a_s > 0 && b_s < 0 && diff_ab <0) begin
					//overflow
					o_ab = {{33{1'b0}},32'h7FFF_FFFF};
					
					end
					else if(a_s < 0 && b_s > 0 && diff_ab > 0) begin
					//overflow
					o_ab = {{33{1'b0}},32'h8000_0000};
					
					end
					else begin
					os_ab ={{33{1'b0}},a_s - b_s} ;
					o_ab = os_ab;
					end	
				end
			S_AND  :
				begin
					and_ab = i_A & i_B;
					o_ab = {{33{1'b0}},and_ab};
				end
			S_OR   :
				begin
					or_ab = i_A|i_B;
					o_ab = {{33{1'b0}},or_ab};
				end
			S_SLT  :
				begin
					if(a_s > b_s )begin
						os_ab = 0;
					end
					else begin
						os_ab = 1;
					end
					o_ab = os_ab;
				end
			S_SRA  :
				begin
					//sra_ab_top = a[31];
					sra_ab = a_s >>> b_s;
					os_ab = {{33{1'b0}},sra_ab};
					o_ab = os_ab;
				end
			S_MUL  :
				begin
				if(o_ab[0] == 0) begin
					o_ab = o_ab + 1'b0;
					o_ab = o_ab >> 1'b1;
				end
				else begin
					o_ab = o_ab + multiplier;
					o_ab = o_ab >> 1'b1;
				end
				end
			S_DIV  :
				begin
					o_ab = o_ab << 1'b1;
					if(o_ab >= divisor_ab) begin
						
						o_ab = o_ab - divisor_ab;
						o_ab[0] = 1'b1;  
						o_ab[64] = 1'b0;
					end
					else begin
						o_ab = o_ab + 1'b0;
						o_ab[64] = 1'b0;
					end
				end
		endcase
	end
	/*always @(negedge i_clk) begin
		if(state == S_DIV)
			if(counter==31) begin
			o_ab = o_ab >> 1'b1;
			end
			else begin
				o_ab = o_ab;
			end
		else begin
			o_ab = o_ab;
		end
		
		end
		*/
	
	
	
    // Todo: Shift register
	always @(posedge i_valid) begin
			
			multiplier = {i_B,{32{1'b0}}};
			divisor_ab = {i_B,{32{1'b0}}};
	end

	/*`	always @(negedge i_valid) begin	
		if(state == S_DIV) begin
			o_ab = o_ab << 1'b1;

		end
		else begin
			o_ab = o_ab ;
		end
	
	end
	/*
	always @(posedge o_ab)
		if(state==S_MUL)begin
			o_ab = o_ab >> 1'b1;
		end
		else if(state==S_DIV)begin
			o_ab = o_ab << 1'b1;
		end
	*/	
	
    // Todo: Sequential always block
    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            state <= S_IDLE;
			
        end
        else begin
            state <= next_state;
        end
    end

endmodule

//source 01_run.f
//nWave&
//dv -no_gui
//read_verilog HW2.v
//exit
