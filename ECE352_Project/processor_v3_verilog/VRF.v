module VRF
(
clock, vreg1, vreg2, vregw,
vdataw, VRFWrite, vdata1, vdata2,
v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15, reset
);

// ------------------------ PORT declaration ------------------------ //
input clock;
input [3:0] vreg1, vreg2, vregw; // change to 4 bit to accomodate 16 registers
input [31:0] vdataw;
input VRFWrite;
input reset;
output [31:0] vdata1, vdata2;
output [31:0] v0, v1, v2, v3, v4, v5, v6, v7, v8, v9, v10, v11, v12, v13, v14, v15;

// ------------------------- Registers/Wires ------------------------ //
reg [31:0] k0, k1, k2, k3, k4, k5, k6, k7, k8, k9, k10, k11, k12, k13, k14, k15;
reg [31:0] vdata1_tmp, vdata2_tmp;

// Asynchronously read data from two registers
always @(*)
begin
	case (vreg1)
		0: vdata1_tmp = k0;
		1: vdata1_tmp = k1;
		2: vdata1_tmp = k2;
		3: vdata1_tmp = k3;
		4: vdata1_tmp = k4;
		5: vdata1_tmp = k5;
		6: vdata1_tmp = k6;
		7: vdata1_tmp = k7;
		8: vdata1_tmp = k8;
		9: vdata1_tmp = k9;
		10: vdata1_tmp = k10;
		11: vdata1_tmp = k11;
		12: vdata1_tmp = k12;
		13: vdata1_tmp = k13;
		14: vdata1_tmp = k14;
		15: vdata1_tmp = k15;
	endcase
	case (vreg2)
		0: vdata2_tmp = k0;
		1: vdata2_tmp = k1;
		2: vdata2_tmp = k2;
		3: vdata2_tmp = k3;
		4: vdata2_tmp = k4;
		5: vdata2_tmp = k5;
		6: vdata2_tmp = k6;
		7: vdata2_tmp = k7;
		8: vdata2_tmp = k8;
		9: vdata2_tmp = k9;
		10: vdata2_tmp = k10;
		11: vdata2_tmp = k11;
		12: vdata2_tmp = k12;
		13: vdata2_tmp = k13;
		14: vdata2_tmp = k14;
		15: vdata2_tmp = k15;
	endcase
end

// Synchronously write data to the vregister file;
// also supports an asynchronous reset, which clears all registers
always @(posedge clock or posedge reset)
begin
	if (reset) begin
		k0 = 0;
		k1 = 0;
		k2 = 0;
		k3 = 0;
		k4 = 0;
		k5 = 0;
		k6 = 0;
		k7 = 0;
		k8 = 0;
		k9 = 0;
		k10 = 0;
		k11 = 0;
		k12 = 0;
		k13 = 0;
		k14 = 0;
		k15 = 0;
	end	else begin
		if (VRFWrite) begin
			case (vregw)
				0: k0 = vdataw;
				1: k1 = vdataw;
				2: k2 = vdataw;
				3: k3 = vdataw;
				4: k4 = vdataw;
				5: k5 = vdataw;
				6: k6 = vdataw;
				7: k7 = vdataw;
				8: k8 = vdataw;
				9: k9 = vdataw;
				10: k10 = vdataw;
				11: k11 = vdataw;
				12: k12 = vdataw;
				13: k13 = vdataw;
				14: k14 = vdataw;
				15: k15 = vdataw;
			endcase
		end
	end
end

// Assign temporary values to the outputs
assign vdata1 = vdata1_tmp;
assign vdata2 = vdata2_tmp;

assign v0 = k0;
assign v1 = k1;
assign v2 = k2;
assign v3 = k3;
assign v4 = k4;
assign v5 = k5;
assign v6 = k6;
assign v7 = k7;
assign v8 = k8;
assign v9 = k9;
assign v10 = k10;
assign v11 = k11;
assign v12 = k12;
assign v13 = k13;
assign v14 = k14;
assign v15 = k15;

endmodule