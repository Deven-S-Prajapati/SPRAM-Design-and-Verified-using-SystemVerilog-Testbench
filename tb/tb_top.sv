`include "enviourment.sv"

module tb_top #(
	parameter integer ADDR_WIDTH = 16,
	parameter integer DATA_WIDTH = 32,
	parameter integer DATA_DEPTH = 2**ADDR_WIDTH/DATA_WIDTH
); 
  	environment env;
  	bit clk;
  	bit rst;

  	//Instatiation of interface
	sp_ram_intf intf(clk,rst);

	//Instatiation of DUT
	sp_ram #(
			.ADDR_WIDTH(ADDR_WIDTH)		,
			.DATA_WIDTH(DATA_WIDTH)		,
			.DATA_DEPTH(DATA_DEPTH)
	)sp_ram_dut(
		 	.data_out	(intf.data_out)	,
	  		.data_in	(intf.data_in) 	,
	  		.address	(intf.address) 	,
	        .rw			(intf.rw)	  	,	 
	  	    .clk		(clk)     	,
	  	    .rst		(rst) 
	);

	initial begin 
		env = new("ENV");
		env.build();
		env.connect(intf);
		env.run(1);
		#100ns;
		$finish;
	end  

	initial begin
		clk = 1'b1;
		forever begin
			#5 clk = ~clk;
		end
	end

	initial begin
		rst = 1'b1;
		#100 rst = 1'b0;
	end

endmodule
