module adder_8bit (in1, in2, out, ALUOp, N, Z);

// ------------------------ PORT declaration ------------------------ //
input [7:0] in1, in2;
output [7:0] out;

// ------------------------- Registers/Wires ------------------------ //
reg [7:0] tmp_out;

// -------------------------- 8 bit ADD Operation ------------------------- //
always @(*)
begin
	tmp_out = in1 + in2;
end

// Assign output
assign out = tmp_out;

endmodule