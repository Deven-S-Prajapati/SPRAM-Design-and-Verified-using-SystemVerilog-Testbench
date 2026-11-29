interface sp_ram_intf #(
	parameter integer ADDR_WIDTH = 16,
	parameter integer DATA_WIDTH = 32,
	parameter integer DATA_DEPTH = 2**ADDR_WIDTH/DATA_WIDTH
)(
	input bit clk, 
	input logic rst
); 
	bit [DATA_WIDTH-1:0] data_out;
	bit [DATA_WIDTH-1:0] data_in;
	bit [ADDR_WIDTH-1:0] address;
	bit                  rw;
endinterface
