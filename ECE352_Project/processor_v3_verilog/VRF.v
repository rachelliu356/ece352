module VRF
(
clock, vreg1, vreg2, vregw,
vdataw, VRFWrite, vdata1, vdata2,
v0, v1, v2, v3, reset
);

// ------------------------ PORT declaration ------------------------ //
input clock;
input [1:0] vreg1, vreg2, vregw;
input [31:0] vdataw;
input VRFWrite;
input reset;
output [31:0] vdata1, vdata2;
output [31:0] v0, v1, v2, v3;

// ------------------------- Registers/Wires ------------------------ //
reg [31:0] k0, k1, k2, k3;
reg [31:0] vdata1_tmp, vdata2_tmp;

// Asynchronously read data from two registers
always @(*)
begin
	case (vreg1)
		0: vdata1_tmp = k0;
		1: vdata1_tmp = k1;
		2: vdata1_tmp = k2;
		3: vdata1_tmp = k3;
	endcase
	case (vreg2)
		0: vdata2_tmp = k0;
		1: vdata2_tmp = k1;
		2: vdata2_tmp = k2;
		3: vdata2_tmp = k3;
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
	end	else begin
		if (VRFWrite) begin
			case (vregw)
				0: k0 = vdataw;
				1: k1 = vdataw;
				2: k2 = vdataw;
				3: k3 = vdataw;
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

endmodule
