`include "transaction.sv"
class driver;

/*-------------------------------------------------------------------------------
-- Interface, port, fields
-------------------------------------------------------------------------------*/
	mailbox gen2drv;
	event genrator_done;
	sp_ram_pkt gen_pkt;
	string name;
	virtual sp_ram_intf drv_vif;	


/*-------------------------------------------------------------------------------
-- Functions
-------------------------------------------------------------------------------*/
	// Constructor
	function new(string name = "name");
		this.name = name;
	endfunction

	// Connect Phase
	function void connect(virtual sp_ram_intf drv_vif, mailbox gen2drv, event genrator_done);
		this.drv_vif = drv_vif;
		this.gen2drv = gen2drv;
		this.genrator_done = genrator_done;
		this.print_log("CONNECTED!");
	endfunction 

	// Run Phase
	task run();
		this.print_log("Waiting for Reset...");
		wait(this.drv_vif.rst == 0);
		this.print_log("Reset Done!");
		->this.genrator_done;
		forever begin
			gen_pkt = new("DRV_PKT");
			@(this.genrator_done);
			this.gen2drv.get(gen_pkt);
			this.print_log("Driving Item...");
			this.drive(gen_pkt);
			this.print_log("Done driving item!");
			->this.genrator_done;
		end		
	endtask

	// Drive Task
	task drive(input sp_ram_pkt gen_pkt);
		@(posedge drv_vif.clk) begin
			drv_vif.address = gen_pkt.address;
			drv_vif.data_in = gen_pkt.data_in;
			drv_vif.rw 		= gen_pkt.rw;
		end
	endtask

	// Logger
	function void print_log(string message);
		$display("%t: [DRV] %s", $time, message);
	endfunction

endclass
