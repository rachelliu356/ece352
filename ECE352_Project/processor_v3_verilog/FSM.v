// ---------------------------------------------------------------------
// Copyright (c) 2007 by University of Toronto ECE 243 development team 
// ---------------------------------------------------------------------
//
// Major Functions:	control processor's datapath
// 
// Input(s):	1. instr: input is used to determine states
//				2. N: if branches, input is used to determine if
//					  negative condition is true
//				3. Z: if branches, input is used to determine if 
//					  zero condition is true
//
// Output(s):	control signals
//
//				** More detail can be found on the course note under
//				   "Multi-Cycle Implementation: The Control Unit"
//
// ---------------------------------------------------------------------

module FSM
(
reset, instr, clock,
N, Z,
PCwrite, AddrSel, MemRead,
MemWrite, IRload, R1Sel, MDRload,
R1Ld, R2Ld, R2Sel, ALU1, ALU2, ALUop, // update signals for R2 modification
ALUOutWrite, RFWrite, RegIn, FlagWrite,//, state
reset_counter_flag, stop_counter_flag,
MemIn, VRFWrite, X1Load, X2Load, VoutSel,
T0Ld, T1Ld, T2Ld, T3Ld,
IR2load // extra credit part
);
	input	[7:0] instr;
	input	N, Z;
	input	reset, clock;
	output	PCwrite, AddrSel, MemRead, MemWrite, IRload, R1Sel, MDRload;
	output	R1Ld, R2Ld, R2Sel, ALU1, ALUOutWrite, RFWrite, RegIn, FlagWrite; // update signals for R2 modification
	output	[2:0] ALU2, ALUop;
	output	reset_counter_flag, stop_counter_flag; // add reset and stop counter flags as control FSM outputs
	output	VRFWrite, X1Load, X2Load, T0Ld, T1Ld, T2Ld, T3Ld; // add signals for vector extension as control FSM outputs
	output 	[2:0] MemIn;
	output IR2load;
	output [1:0] VoutSel;
	//output	[3:0] state;
	
	reg [4:0]	state; // 5 bit state to support c3_nop
	reg	PCwrite, AddrSel, MemRead, MemWrite, IRload, R1Sel, MDRload;
	reg	R1Ld, R2Ld, R2Sel, ALU1, ALUOutWrite, RFWrite, RegIn, FlagWrite; // update for R2 modificaiton
	reg	[2:0] ALU2, ALUop;
	reg	reset_counter_flag, stop_counter_flag; // add reset and stop counter flags as registers (assigned in always block)
	reg [2:0] t_index; // for keeping track of which T register we are loading/storing
	reg	VRFWrite, X1Load, X2Load, T0Ld, T1Ld, T2Ld, T3Ld; // add vector extension signals as registers
	reg [2:0] MemIn;
	reg IR2load;
	reg [1:0] VoutSel;
	
	
	// state constants (note: asn = add/sub/nand, asnsh = add/sub/nand/shift)
	parameter [4:0] reset_s = 0, c1 = 1, c2 = 2, c3_asn = 3,
					c4_asnsh = 4, c3_shift = 5, c3_ori = 6,
					c4_ori = 7, c5_ori = 8, c3_load = 9, c4_load = 10,
					c3_store = 11, c3_bpz = 12, c3_bz = 13, c3_bnz = 14, c3_stop = 15, c3_nop = 16,
					c3_vload = 17, c4_vload = 18,
					c3_vstore = 19,
					c3_vadd = 20, c4_vadd = 21, c5_vadd = 22,
					c3_fetch2 = 23, c4_vx = 24, c5_vmul = 25;
	
	// determines the next state based upon the current state; supports
	// asynchronous reset
	always @(posedge clock or posedge reset)
	begin
		if (reset) 
		begin
			state = reset_s;
			reset_counter_flag <= 1'b1;
			stop_counter_flag <= 1'b0;
			t_index <= 3'b0;
		end
		else
		begin
			reset_counter_flag <= 1'b0;
			case(state)
				reset_s:	state = c1; 		// reset state
				c1:			state = c2; 		// cycle 1
				c2:			begin				// cycle 2
								if(instr[3:0] == 4'b0100 | instr[3:0] == 4'b0110 | instr[3:0] == 4'b1000) state = c3_asn;
								else if( instr[2:0] == 3'b011 ) state = c3_shift;
								else if( instr[2:0] == 3'b111 ) state = c3_ori;
								else if( instr[3:0] == 4'b0000 ) state = c3_load;
								else if( instr[3:0] == 4'b0010 ) state = c3_store;
								else if( instr[3:0] == 4'b1101 ) state = c3_bpz;
								else if( instr[3:0] == 4'b0101 ) state = c3_bz;
								else if( instr[3:0] == 4'b1001 ) state = c3_bnz;
								// else if( instr[3:0] == 4'b1010 ) state = c3_vload;
								// else if( instr[3:0] == 4'b1100 ) state = c3_vstore;
								// else if( instr[3:0] == 4'b1110 ) state = c3_vadd;
								else if( instr[3:0] == 4'b1010 | instr[3:0] == 4'b1110 ) state = c3_fetch2; // vector ops and MOVI
								else if( instr == 8'b00000001 ) begin
									state = c3_stop; // stop opcode: 00000001
									stop_counter_flag <= 1'b1; // stop counter in instruction decode stage when stop detected
								end
								else if( instr == 8'b10000001 ) state = c3_nop; // nop opcode: 10000001
								else state = 0;
							end
				c3_asn:		state = c4_asnsh;	// cycle 3: ADD SUB NAND
				c4_asnsh:	state = c1;			// cycle 4: ADD SUB NAND/SHIFT
				c3_shift:	state = c4_asnsh;	// cycle 3: SHIFT
				c3_ori:		state = c4_ori;		// cycle 3: ORI
				c4_ori:		state = c5_ori;		// cycle 4: ORI
				c5_ori:		state = c1;			// cycle 5: ORI
				c3_load:	state = c4_load;	// cycle 3: LOAD
				c4_load:	state = c1; 		// cycle 4: LOAD
				c3_store:	state = c1; 		// cycle 3: STORE
				c3_bpz:		state = c1; 		// cycle 3: BPZ
				c3_bz:		state = c1; 		// cycle 3: BZ
				c3_bnz:		state = c1; 		// cycle 3: BNZ
				c3_stop: 	begin
					state = c3_stop;	// cycle 3: STOP, infinite loop at stop
					stop_counter_flag <= 1'b1; // keep stop counter flag high on stop
				end
				c3_nop:		state = c1; 		// cycle 3: NOP, go back to fetch
				c3_vload: 	begin				// cycle 3: VLOAD, stay in this state until all 4 T registers are loaded
					if (t_index == 3) begin
						t_index <= 3'b0;
						state = c4_vload;
					end
					else 
						t_index <= t_index + 3'b1;
				end
				c4_vload: 	state = c1; 		// cycle 4: VLOAD, write to VRF, then go back to fetch
				c3_vstore: begin				// cycle 3: VSTORE, stay in this state until all 4 T registers are loaded, then go back to fetch
					if (t_index == 3) begin
						t_index <= 3'b0;
						state = c1;
					end
					else 
						t_index <= t_index + 3'b1;
				end
				// c3_vadd: 	state = c4_vadd;	// cycle 3: VADD, select added elements NOT NEEDED because VoutSel is by default 0
													// so it already has the added elements value on the wire
				c3_vadd:	state = c4_vadd;	// cycle 3: VADD, load elements to T registers
				c4_vadd: 	state = c1;			// cycle 4: VADD, write to VRF, then go back to fetch
				c3_fetch2: begin 				// second fetch (byte 2 of IR), decode for vector instructions and MOVI
					if (instr[3:0] == 4'b1110)      state = c4_load;   // MOVI: imm8 is in MDR, reuse load to write to RF using data in MDR (same control signals)
					else if (instr[7:6] == 2'b00)   state = c3_vload;  // VLOAD
					else                            state = c4_vx;     // VSTORE / VADD / VMUL
				end
				c4_vx: begin // these instructions need X1 and X2, load these in this cycle
					if (instr[7:6] == 2'b01)        state = c3_vstore;
					else if (instr[7:6] == 2'b10)   state = c3_vadd;
					else                            state = c5_vmul;
				end
				c5_vmul: state = c4_vadd;       // reuse cycle 4 of VADD to write result to VRF (same control signals)
							endcase
						end
					end

	// sets the control sequences based upon the current state and instruction
	always @(*)
	begin
		IR2load = 0;
		case (state)
			reset_s:	//control = 19'b0000000000000000000;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1Ld = 0;
					R2Ld = 0;
					R2Sel = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;
					MemIn = 3'b0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					VoutSel = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
				end					
			c1: 		//control = 19'b1110100000010000000;
				begin
					PCwrite = 1;
					AddrSel = 1;
					MemRead = 1;
					MemWrite = 0;
					IRload = 1;
					R1Sel = 0;
					MDRload = 0;
					R1Ld = 0;
					R2Ld = 0;
					R2Sel = 0;
					ALU1 = 0;
					ALU2 = 3'b001;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;
					MemIn = 3'b0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					VoutSel = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
				end	
			c2: 		//control = 19'b0000000100000000000;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1Ld = 1;
					R2Ld = 1;
					R2Sel = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;
					MemIn = 3'b0;
					VRFWrite = 0;
					X1Load = 0; // load X1 and X2 in case we need, like how we load R1 and R2 // change back to 0 for extra credit part
					X2Load = 0;
					VoutSel = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
				end
			c3_asn:		begin
							if ( instr[3:0] == 4'b0100 ) 		// add
								//control = 19'b0000000010000001001;
							begin
								PCwrite = 0;
								AddrSel = 0;
								MemRead = 0;
								MemWrite = 0;
								IRload = 0;
								R1Sel = 0;
								MDRload = 0;
								R1Ld = 0;
								R2Ld = 0;
								R2Sel = 0;
								ALU1 = 1;
								ALU2 = 3'b000;
								ALUop = 3'b000;
								ALUOutWrite = 1;
								RFWrite = 0;
								RegIn = 0;
								FlagWrite = 1;
								MemIn = 3'b0;
								VRFWrite = 0;
								X1Load = 0;
								X2Load = 0;
								VoutSel = 0;
								T0Ld = 0;
								T1Ld = 0;
								T2Ld = 0;
								T3Ld = 0;
							end	
							else if ( instr[3:0] == 4'b0110 ) 	// sub
								//control = 19'b0000000010000011001;
							begin
								PCwrite = 0;
								AddrSel = 0;
								MemRead = 0;
								MemWrite = 0;
								IRload = 0;
								R1Sel = 0;
								MDRload = 0;
								R1Ld = 0;
								R2Ld = 0;
								R2Sel = 0;
								ALU1 = 1;
								ALU2 = 3'b000;
								ALUop = 3'b001;
								ALUOutWrite = 1;
								RFWrite = 0;
								RegIn = 0;
								FlagWrite = 1;
								MemIn = 3'b0;
								VRFWrite = 0;
								X1Load = 0;
								X2Load = 0;
								VoutSel = 0;
								T0Ld = 0;
								T1Ld = 0;
								T2Ld = 0;
								T3Ld = 0;
							end
							else 							// nand
								//control = 19'b0000000010000111001;
							begin
								PCwrite = 0;
								AddrSel = 0;
								MemRead = 0;
								MemWrite = 0;
								IRload = 0;
								R1Sel = 0;
								MDRload = 0;
								R1Ld = 0;
								R2Ld = 0;
								R2Sel = 0;
								ALU1 = 1;
								ALU2 = 3'b000;
								ALUop = 3'b011;
								ALUOutWrite = 1;
								RFWrite = 0;
								RegIn = 0;
								FlagWrite = 1;
								MemIn = 3'b0;
								VRFWrite = 0;
								X1Load = 0;
								X2Load = 0;
								VoutSel = 0;
								T0Ld = 0;
								T1Ld = 0;
								T2Ld = 0;
								T3Ld = 0;
							end
				   		end
			c4_asnsh: 	//control = 19'b0000000000000000100;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1Ld = 0;
					R2Ld = 0;
					R2Sel = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 1;
					RegIn = 0;
					FlagWrite = 0;
					MemIn = 3'b0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					VoutSel = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
				end
			c3_shift: 	//control = 19'b0000000011001001001;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1Ld = 0;
					R2Ld = 0;
					R2Sel = 0;
					ALU1 = 1;
					ALU2 = 3'b100;
					ALUop = 3'b100;
					ALUOutWrite = 1;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 1;
					MemIn = 3'b0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					VoutSel = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
				end
			c3_ori: 	//control = 19'b0000010100000000000;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 1;
					MDRload = 0;
					R1Ld = 1;
					R2Ld = 1;
					R2Sel = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;
					MemIn = 3'b0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					VoutSel = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
				end
			c4_ori: 	//control = 19'b0000000010110101001;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1Ld = 0;
					R2Ld = 0;
					R2Sel = 0;
					ALU1 = 1;
					ALU2 = 3'b011;
					ALUop = 3'b010;
					ALUOutWrite = 1;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 1;
					MemIn = 3'b0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					VoutSel = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
				end
			c5_ori: 	//control = 19'b0000010000000000100;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 1;
					MDRload = 0;
					R1Ld = 0;
					R2Ld = 0;
					R2Sel = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 1;
					RegIn = 0;
					FlagWrite = 0;
					MemIn = 3'b0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					VoutSel = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
				end
			c3_load: 	//control = 19'b0010001000000000000;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 1;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 1;
					R1Ld = 0;
					R2Ld = 0;
					R2Sel = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;
					MemIn = 3'b0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					VoutSel = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
				end
			c4_load: 	//control = 19'b0000000000000001110;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1Ld = 0;
					R2Ld = 0;
					R2Sel = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 1;
					RFWrite = 1;
					RegIn = 1;
					FlagWrite = 0;
					MemIn = 3'b0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					VoutSel = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
				end
			c3_store: 	//control = 19'b0001000000000000000;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 1;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1Ld = 0;
					R2Ld = 0;
					R2Sel = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;
					MemIn = 3'b100; // change this after vector extension change for MemIn
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					VoutSel = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
				end
			c3_bpz: 	//control = {~N,18'b000000000100000000};
				begin
					PCwrite = ~N;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1Ld = 0;
					R2Ld = 0;
					R2Sel = 0;
					ALU1 = 0;
					ALU2 = 3'b010;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;
					MemIn = 3'b0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					VoutSel = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
				end
			c3_bz: 		//control = {Z,18'b000000000100000000};
				begin
					PCwrite = Z;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1Ld = 0;
					R2Ld = 0;
					R2Sel = 0;
					ALU1 = 0;
					ALU2 = 3'b010;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;
					MemIn = 3'b0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					VoutSel = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
				end
			c3_bnz: 	//control = {~Z,18'b000000000100000000};
				begin
					PCwrite = ~Z;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1Ld = 0;
					R2Ld = 0;
					R2Sel = 0;
					ALU1 = 0;
					ALU2 = 3'b010;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;
					MemIn = 3'b0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					VoutSel = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
				end
			c3_stop: 		//control = 19'b0000000000000000000;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1Ld = 0;
					R2Ld = 0;
					R2Sel = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;
					MemIn = 3'b0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					VoutSel = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
				end
			c3_nop: 		//control = 19'b0000000000000000000;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1Ld = 0;
					R2Ld = 0;
					R2Sel = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;
					MemIn = 3'b0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					VoutSel = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
				end
			c3_vload:	
				begin
					PCwrite = 0;
					AddrSel = 0; // select R2
					MemRead = 1; // read from MEM
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1Ld = 0;
					R2Ld = 1; // update R2
					R2Sel = 1; // increment R2
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;
					MemIn = 3'b0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					VoutSel = 1; // load T registers from MEM
					T0Ld = t_index == 3'b000; // load to T registers
					T1Ld = t_index == 3'b001;
					T2Ld = t_index == 3'b010;
					T3Ld = t_index == 3'b011;
				end
			c4_vload:	
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0; 
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1Ld = 0;
					R2Ld = 0;
					R2Sel = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;
					MemIn = 3'b0;
					VRFWrite = 1; // write to VRF
					X1Load = 0;
					X2Load = 0;
					VoutSel = 0;
					T0Ld = 0; 
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
				end
			c3_vstore:	
				begin
					PCwrite = 0;
					AddrSel = 0; // select R2
					MemRead = 0;
					MemWrite = 1; // write to MEM
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1Ld = 0;
					R2Ld = 1; // update R2
					R2Sel = 1; // increment R2
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;
					MemIn = t_index; // choose which element of X1 we are storing
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					VoutSel = 0; 
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
				end
			c3_vadd:	
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1Ld = 0;
					R2Ld = 0;
					R2Sel = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;
					MemIn = 3'b0; 
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					VoutSel = 0; 
					T0Ld = 1; // load added elements of X1 and X2 to T registers
					T1Ld = 1;
					T2Ld = 1;
					T3Ld = 1;
				end
			c4_vadd:	
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1Ld = 0;
					R2Ld = 0;
					R2Sel = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;
					MemIn = 3'b0; 
					VRFWrite = 1; // write to VRF
					X1Load = 0;
					X2Load = 0;
					VoutSel = 0; 
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
				end
			c3_fetch2:
				begin
					PCwrite = 1;
					AddrSel = 1;
					MemRead = 1;
					MemWrite = 0;
					IRload = 0;
					IR2load = 1;       // byte 2 goes into IR2
					R1Sel = 0;
					MDRload = 1;       // byte 2 also goes into MDR (used by MOVI, save a cycle)
					R1Ld = 0;  
					R2Ld = 0;  
					R2Sel = 0;
					ALU1 = 0;
					ALU2 = 3'b001;	   // advance PC because of reading second byte
					ALUop = 3'b000;
					ALUOutWrite = 0;  
					RFWrite = 0;  
					RegIn = 0;  
					FlagWrite = 0;
					MemIn = 3'b0;  
					VRFWrite = 0;  
					X1Load = 0;  
					X2Load = 0;
					VoutSel = 0;
					T0Ld = 0;  
					T1Ld = 0;  
					T2Ld = 0;  
					T3Ld = 0;
				end
			c4_vx:
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					IR2load = 0;
					R1Sel = 0;
					MDRload = 0;
					R1Ld = 0;
					R2Ld = 0;
					R2Sel = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;
					MemIn = 3'b0;
					VRFWrite = 0;
					X1Load = 1; // load X1 in case we need
					X2Load = 1; // load X2 in case we need
					VoutSel = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
				end
			c5_vmul:
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					IR2load = 0;
					R1Sel = 0;
					MDRload = 0;
					R1Ld = 0;
					R2Ld = 0;
					R2Sel = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;
					MemIn = 3'b0;
					VRFWrite = 0;
					X1Load = 0; 
					X2Load = 0; 
					VoutSel = 2'b10; // select multiplier output for multiplied
					T0Ld = 1; // load values to T registers
					T1Ld = 1;
					T2Ld = 1;
					T3Ld = 1;
				end
			default:	//control = 19'b0000000000000000000;
				begin
					PCwrite = 0;
					AddrSel = 0;
					MemRead = 0;
					MemWrite = 0;
					IRload = 0;
					R1Sel = 0;
					MDRload = 0;
					R1Ld = 0;
					R2Ld = 0;
					R2Sel = 0;
					ALU1 = 0;
					ALU2 = 3'b000;
					ALUop = 3'b000;
					ALUOutWrite = 0;
					RFWrite = 0;
					RegIn = 0;
					FlagWrite = 0;
					MemIn = 3'b0;
					VRFWrite = 0;
					X1Load = 0;
					X2Load = 0;
					VoutSel = 0;
					T0Ld = 0;
					T1Ld = 0;
					T2Ld = 0;
					T3Ld = 0;
				end
		endcase
	end
	
endmodule
