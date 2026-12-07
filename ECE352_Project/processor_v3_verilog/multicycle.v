// ---------------------------------------------------------------------
// Copyright (c) 2007 by University of Toronto ECE 243 development team 
// ---------------------------------------------------------------------
//
// Major Functions:	a simple processor which operates basic mathematical
//					operations as follow:
//					(1)loading, (2)storing, (3)adding, (4)subtracting,
//					(5)shifting, (6)oring, (7)branch if zero,
//					(8)branch if not zero, (9)branch if positive zero
//					 
// Input(s):		1. KEY0(reset): clear all values from registers,
//									reset flags condition, and reset
//									control FSM
//					2. KEY1(clock): manual clock controls FSM and all
//									synchronous components at every
//									positive clock edge
//
//
// Output(s):		1. HEX Display: display registers value K3 to K1
//									in hexadecimal format
//
//					** For more details, please refer to the document
//					   provided with this implementation
//
// ---------------------------------------------------------------------

module multicycle
(
SW, KEY, HEX0, HEX1, HEX2, HEX3,
HEX4, HEX5, LEDR
);

// ------------------------ PORT declaration ------------------------ //
input	[1:0] KEY;
input [4:0] SW;
output	[6:0] HEX0, HEX1, HEX2, HEX3;
output	[6:0] HEX4, HEX5;
output reg [17:0] LEDR;

// ------------------------- Registers/Wires ------------------------ //
wire	clock, reset;
wire	IRLoad, MDRLoad, MemRead, MemWrite, PCWrite, RegIn, AddrSel;
wire	ALU1, ALUOutWrite, FlagWrite, R1R2Load, R1Sel, RFWrite;
wire	[7:0] R2wire, PCwire, R1wire, RFout1wire, RFout2wire;
wire	[7:0] ALU1wire, ALU2wire, ALUwire, ALUOut, MDRwire, MEMwire;
wire	[7:0] IR, SE4wire, ZE5wire, ZE3wire, AddrWire, RegWire;
wire	[7:0] reg0, reg1, reg2, reg3;
wire	[7:0] constant;
wire	[2:0] ALUOp, ALU2;
wire	[1:0] R1_in;
wire	Nwire, Zwire;
reg		N, Z;
wire  	reset_counter_flag, stop_counter_flag; // add flags to reset and stop the counter, flags are output signals of control FSM (wires)
reg  	[15:0] perf_counter; // 16 bit performance counter register
// wires for VRF block
wire  	VRFWrite;
wire  	[31:0] VRFout1wire, VRFout2wire;
wire	[31:0] vreg0, vreg1, vreg2, vreg3, vreg4, vreg5, vreg6, vreg7, vreg8, vreg9, vreg10, vreg11, vreg12, vreg13, vreg14, vreg15, VRegwire;
// wires for X1 and X2
wire 	X1Load, X2Load;
wire 	[31:0] X1wire, X2wire;
// wires for T0 - T3
wire  	[1:0] VoutSel; // change to 2 bit for multiply instruction  
wire  	T0Ld, T1Ld, T2Ld, T3Ld;
wire  	[7:0] T0wire, T1wire, T2wire, T3wire;
wire   	[7:0] T0Adderwire, T1Adderwire, T2Adderwire, T3Adderwire;
// wire  	[31:0] VRegwire;
// wires for MemIn
wire  	[7:0] MemInwire;
wire  	[2:0] MemIn;
// wires for modifying R2
wire  	R2Sel;
wire  	[7:0]  Onewire, R2Muxwire, R2Adderwire;
// for extra credit part
wire 	IR2load;
wire 	[7:0] IR2;
wire 	[7:0] T0Mulwire, T1Mulwire, T2Mulwire, T3Mulwire;


// ------------------------ Input Assignment ------------------------ //
assign	clock = KEY[1];
assign	reset =  ~KEY[0]; // KEY is active high
assign  Onewire = 8'b1;


// ------------------- DE2 compatible HEX display ------------------- //
// --------------------- HEX Performance Counter -------------------  //
HEXs	HEX_display(
	.in0(reg0),.in1(reg1),
	.in2(SW[2] ? perf_counter[15:8] : reg2), .in3(SW[2] ? perf_counter[7:0]  : reg3), // display upper and lower 8 bits of performance counter
																					  // if SW[2] == 1, else display whatever it was doing before
	.selH(SW[0] | SW[2]), // enabled when SW[2] == 1 too
	.out0(HEX0),.out1(HEX1),.out2(HEX2),.out3(HEX3),
	.out4(HEX4),.out5(HEX5)
);
// ----------------- END DE2 compatible HEX display ----------------- //

/*
// ------------------- DE1 compatible HEX display ------------------- //
chooseHEXs	HEX_display(
	.in0(reg0),.in1(reg1),.in2(reg2),.in3(reg3),
	.out0(HEX0),.out1(HEX1),.select(SW[1:0])
);
// turn other HEX display off
assign HEX2 = 7'b1111111;
assign HEX3 = 7'b1111111;
assign HEX4 = 7'b1111111;
assign HEX5 = 7'b1111111;
assign HEX6 = 7'b1111111;
assign HEX7 = 7'b1111111;
// ----------------- END DE1 compatible HEX display ----------------- //
*/

FSM		Control(
	.reset(reset),.clock(clock),.N(N),.Z(Z),.instr(IR), // take entire IR instead of just IR[3:0] because of stop and nop instructions
	.PCwrite(PCWrite),.AddrSel(AddrSel),.MemRead(MemRead),.MemWrite(MemWrite),
	.IRload(IRLoad),.R1Sel(R1Sel),.MDRload(MDRLoad),.R1Ld(R1Ld),.R2Ld(R2Ld),.R2Sel(R2Sel), //  modify for R2
	.ALU1(ALU1),.ALUOutWrite(ALUOutWrite),.RFWrite(RFWrite),.RegIn(RegIn),
	.FlagWrite(FlagWrite),.ALU2(ALU2),.ALUop(ALUOp), 
	.reset_counter_flag(reset_counter_flag), .stop_counter_flag(stop_counter_flag), // set stop and reset counter flags from control FSM outputs
	.MemIn(MemIn),.VRFWrite(VRFWrite),.X1Load(X1Load),.X2Load(X2Load), // set control signals from FSM outputs
	.VoutSel(VoutSel),.T0Ld(T0Ld),.T1Ld(T1Ld),.T2Ld(T2Ld),.T3Ld(T3Ld),
	.IR2load(IR2load)
);

memory	DataMem(
	.MemRead(MemRead),.wren(MemWrite),.clock(clock),
	.address(AddrWire),.data(MemInwire),.q(MEMwire)
);

ALU		ALU(
	.in1(ALU1wire),.in2(ALU2wire),.out(ALUwire),
	.ALUOp(ALUOp),.N(Nwire),.Z(Zwire)
);

RF		RF_block(
	.clock(clock),.reset(reset),.RFWrite(RFWrite),
	.dataw(RegWire),.reg1(R1_in),.reg2(IR[5:4]),
	.regw(R1_in),.data1(RFout1wire),.data2(RFout2wire),
	.r0(reg0),.r1(reg1),.r2(reg2),.r3(reg3)
);

VRF		VRF_block(
	.clock(clock),.reset(reset),.VRFWrite(VRFWrite),
	.vdataw(VRegwire),.vreg1(IR2[7:4]),.vreg2(IR2[3:0]),.vregw(IR2[7:4]),//.vreg1(IR[7:6]),.vreg2(IR[5:4]),.vregw(IR[7:6]), change for extra credit change
	.vdata1(VRFout1wire),.vdata2(VRFout2wire),
	.v0(vreg0),.v1(vreg1),.v2(vreg2),.v3(vreg3),.v4(vreg4),.v5(vreg5),.v6(vreg6),.v7(vreg7),.v8(vreg8),.v9(vreg9),
	.v10(vreg10),.v11(vreg11),.v12(vreg12),.v13(vreg13),.v14(vreg14),.v15(vreg15)
);

register_8bit	IR_reg(
	.clock(clock),.aclr(reset),.enable(IRLoad),
	.data(MEMwire),.q(IR)
);

register_8bit 	IR2_reg(
	.clock(clock),.aclr(reset),.enable(IR2load),
	.data(MEMwire),.q(IR2)
);

register_8bit	MDR_reg(
	.clock(clock),.aclr(reset),.enable(MDRLoad),
	.data(MEMwire),.q(MDRwire)
);

register_8bit	PC(
	.clock(clock),.aclr(reset),.enable(PCWrite),
	.data(ALUwire),.q(PCwire)
);

register_8bit	R1(
	.clock(clock),.aclr(reset),.enable(R1Ld),
	.data(RFout1wire),.q(R1wire)
);

register_8bit	R2(
	.clock(clock),.aclr(reset),.enable(R2Ld),
	.data(R2Muxwire),.q(R2wire)
);

register_8bit	ALUOut_reg(
	.clock(clock),.aclr(reset),.enable(ALUOutWrite),
	.data(ALUwire),.q(ALUOut)
);

register_8bit	T0(
	.clock(clock),.aclr(reset),.enable(T0Ld),
	.data(T0wire),.q(VRegwire[31:24])
);

register_8bit	T1(
	.clock(clock),.aclr(reset),.enable(T1Ld),
	.data(T1wire),.q(VRegwire[23:16])
);

register_8bit	T2(
	.clock(clock),.aclr(reset),.enable(T2Ld),
	.data(T2wire),.q(VRegwire[15:8])
);

register_8bit	T3(
	.clock(clock),.aclr(reset),.enable(T3Ld),
	.data(T3wire),.q(VRegwire[7:0])
);

register_4x8bit X1(
	.clock(clock),.aclr(reset),.enable(X1Load),
	.data(VRFout1wire),.q(X1wire)
);

register_4x8bit X2(
	.clock(clock),.aclr(reset),.enable(X2Load),
	.data(VRFout2wire),.q(X2wire)
);

mux2to1_2bit		R1Sel_mux(
	.data0x(IR[7:6]),.data1x(constant[1:0]),
	.sel(R1Sel),.result(R1_in)
);

mux2to1_8bit 		AddrSel_mux(
	.data0x(R2wire),.data1x(PCwire),
	.sel(AddrSel),.result(AddrWire)
);

mux2to1_8bit 		RegMux(
	.data0x(ALUOut),.data1x(MDRwire),
	.sel(RegIn),.result(RegWire)
);

mux2to1_8bit 		ALU1_mux(
	.data0x(PCwire),.data1x(R1wire),
	.sel(ALU1),.result(ALU1wire)
);

mux5to1_8bit 		T0_mux(
	.data0x(T0Adderwire),.data1x(MEMwire),.data2x(T0Mulwire),
	.data3x(8'b0),.data4x(8'b0), // reuse 5 to 1 mux instead of making a 3 to 1 because i am lazy
	.sel({1'b0,VoutSel}),.result(T0wire)
);

mux5to1_8bit 		T1_mux(
	.data0x(T1Adderwire),.data1x(MEMwire),.data2x(T1Mulwire),
	.data3x(8'b0),.data4x(8'b0), // reuse 5 to 1 mux instead of making a 3 to 1 because i am lazy
	.sel({1'b0,VoutSel}),.result(T1wire)
);

mux5to1_8bit 		T2_mux(
	.data0x(T2Adderwire),.data1x(MEMwire),.data2x(T2Mulwire),
	.data3x(8'b0),.data4x(8'b0), // reuse 5 to 1 mux instead of making a 3 to 1 because i am lazy
	.sel({1'b0,VoutSel}),.result(T2wire)
);

mux5to1_8bit 		T3_mux(
	.data0x(T3Adderwire),.data1x(MEMwire),.data2x(T3Mulwire),
	.data3x(8'b0),.data4x(8'b0), // reuse 5 to 1 mux instead of making a 3 to 1 because i am lazy
	.sel({1'b0,VoutSel}),.result(T3wire)
);

mux2to1_8bit 		R2_mux(
	.data0x(RFout2wire),.data1x(R2Adderwire),
	.sel(R2Sel),.result(R2Muxwire)
);

mux5to1_8bit 		ALU2_mux(
	.data0x(R2wire),.data1x(constant),.data2x(SE4wire),
	.data3x(ZE5wire),.data4x(ZE3wire),.sel(ALU2),.result(ALU2wire)
);

mux5to1_8bit 		MemIn_mux(
	.data0x(X1wire[31:24]),.data1x(X1wire[23:16]),.data2x(X1wire[15:8]),
	.data3x(X1wire[7:0]),.data4x(R1wire),.sel(MemIn),.result(MemInwire)
);

adder_8bit 		R2_adder(
	.in1(R2wire),.in2(Onewire),.out(R2Adderwire)
);

adder_8bit 		T0_adder(
	.in1(X1wire[31:24]),.in2(X2wire[31:24]),.out(T0Adderwire)
);

adder_8bit 		T1_adder(
	.in1(X1wire[23:16]),.in2(X2wire[23:16]),.out(T1Adderwire)
);

adder_8bit 		T2_adder(
	.in1(X1wire[15:8]),.in2(X2wire[15:8]),.out(T2Adderwire)
);

adder_8bit 		T3_adder(
	.in1(X1wire[7:0]),.in2(X2wire[7:0]),.out(T3Adderwire)
);

mult_8bit 		T0_mult( // multipliers
	.in1(X1wire[31:24]),.in2(X2wire[31:24]),.out(T0Mulwire)
	);

mult_8bit 		T1_mult(
	.in1(X1wire[23:16]),.in2(X2wire[23:16]),.out(T1Mulwire)
	);
mult_8bit 		T2_mult(
	.in1(X1wire[15:8]), .in2(X2wire[15:8]), .out(T2Mulwire)
	);
mult_8bit 		T3_mult(
	.in1(X1wire[7:0]),  .in2(X2wire[7:0]),  .out(T3Mulwire)
	);

sExtend		SE4(.in(IR[7:4]),.out(SE4wire));
zExtend		ZE3(.in(IR[5:3]),.out(ZE3wire));
zExtend		ZE5(.in(IR[7:3]),.out(ZE5wire));
// define parameter for the data size to be extended
defparam	SE4.n = 4;
defparam	ZE3.n = 3;
defparam	ZE5.n = 5;

always@(posedge clock or posedge reset)
begin
if (reset)
	begin
	N <= 0;
	Z <= 0;
	end
else
if (FlagWrite)
	begin
	N <= Nwire;
	Z <= Zwire;
	end
end

// increment or reset performance counter based on flags
always@(posedge clock or posedge reset)
begin
	if (reset)
		perf_counter <= 16'b0;
	else if (reset_counter_flag)
		perf_counter <= 16'b0;
	else if (!stop_counter_flag)
		perf_counter <= perf_counter + 16'b1;
end

// ------------------------ Assign Constant 1 ----------------------- //
assign	constant = 1;

// ------------------------- LEDs Indicator ------------------------- //
always @ (*)
begin

    case({SW[4],SW[3]})
    2'b00:
    begin
      LEDR[9] = 0;
      LEDR[8] = 0;
      LEDR[7] = PCWrite;
      LEDR[6] = AddrSel;
      LEDR[5] = MemRead;
      LEDR[4] = MemWrite;
      LEDR[3] = IRLoad;
      LEDR[2] = R1Sel;
      LEDR[1] = MDRLoad;
      LEDR[0] = R1R2Load;
    end

    2'b01:
    begin
      LEDR[9] = ALU1;
      LEDR[8:6] = ALU2[2:0];
      LEDR[5:3] = ALUOp[2:0];
      LEDR[2] = ALUOutWrite;
      LEDR[1] = RFWrite;
      LEDR[0] = RegIn;
    end

    2'b10:
    begin
      LEDR[9] = 0;
      LEDR[8] = 0;
      LEDR[7] = FlagWrite;
      LEDR[6:2] = constant[7:3];
      LEDR[1] = N;
      LEDR[0] = Z;
    end

    2'b11:
    begin
      LEDR[9:0] = 10'b0;
    end
  endcase
end
endmodule
