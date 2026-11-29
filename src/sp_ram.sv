module sp_ram#(
	parameter integer ADDR_WIDTH = 16,
	parameter integer DATA_WIDTH = 32,
	parameter integer DATA_DEPTH = 2**ADDR_WIDTH/DATA_WIDTH,
) (
	output  reg [DATA_WIDTH-1:0] data_out,
	 input wire [DATA_WIDTH-1:0] data_in,
	 input wire [ADDR_WIDTH-1:0] address,
	 input wire                  rw, //rw == 1 --> WRITE
	 input wire                  clk,
	 input wire                  rst
);
	
	bit [DATA_WIDTH-1:0][DATA_DEPTH-1:0] mem;

	always_ff @(posedge clk) begin
		if(rst) begin
			for (int i = 0; i < DATA_DEPTH; i++) begin
				mem[i] <= 'h0;
			end
		end else begin
			if (rw) begin
				mem[address[ADDR_WIDTH-1:$clog2(DATA_WIDTH)]] <= data_in;
			end
			else begin 
				data_out <= mem[address[ADDR_WIDTH-1:$clog2(DATA_WIDTH)]];
			end
		end
	end

endmodule
