`ifndef GAURD_TRANSACTION
	`define GAURD_TRANSACTION
class sp_ram_pkt#(
	parameter integer ADDR_WIDTH = 16,
	parameter integer DATA_WIDTH = 32,
	parameter integer DATA_DEPTH = 2**ADDR_WIDTH/DATA_WIDTH
);

/*-------------------------------------------------------------------------------
-- Interface, port, fields
-------------------------------------------------------------------------------*/
	string name;
	logic [DATA_WIDTH-1:0] data_out;
	rand bit [DATA_WIDTH-1:0] data_in;
	randc bit [ADDR_WIDTH-1:0] address;
	bit                  rw;

	// Class Constraints
	constraint addr_range {
		address inside {['h0:'hFFFF]};
	}

/*-------------------------------------------------------------------------------
-- Functions
-------------------------------------------------------------------------------*/
	// Constructor
	function new(string name = "name");
		this.name = name;
	endfunction

	// Print
	function void print ();
		$display("NAME = %0s",this.name);
		$display("DATA IN = %0x",this.data_in);
		$display("DATA OUT = %0x",this.data_out);
		$display("ADDRESS = %0x",this.address);
		if (this.rw == 1) begin
			$display("IT'S A WRITE TRANSACTION");
		end else begin
			$display("IT'S A READ TRANSACTION");
		end
	endfunction


	covergroup sp_ram_cg();
	   	
	   	coverpoint rw {
	   		bins write = {1};
	   		bins read =  {0};
	   	}

	   	// coverpoint address {
	   	// 	bins valid_page = {[0,4028]};
	   	// }
	   	
	endgroup


endclass
`endif
