module register_4x8bit (
	aclr,
	clock,
	data,
	enable,
	q);

	input	  aclr;
	input	  clock;
	input	[31:0]  data;
	input	  enable;
	output reg	[31:0]  q;
	
	always @(posedge clock, posedge aclr)
	begin
		if (aclr)
			q <= 32'b0;
		else if (enable)
			q <= data;
	end

endmodule