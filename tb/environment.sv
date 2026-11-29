`include "driver.sv"
`include "generator.sv"
`include "monitor.sv"
`include "scoreboard.sv"
class environment;

/*-------------------------------------------------------------------------------
-- Interface, port, fields
-------------------------------------------------------------------------------*/
	string name;
	genrator gen_handle;
	driver drv_handle;
	monitor mon_handle; 
	scoreboard scb_handle; 
	mailbox gen2drv;
	event generator_done;
	event mon_done;
	mailbox mon2scb;
	virtual sp_ram_intf drv_vif;
	virtual sp_ram_intf mon_vif;	

/*-------------------------------------------------------------------------------
-- Functions
-------------------------------------------------------------------------------*/
	// Constructor
	function new(string name = "name");
		this.name = name;
	endfunction

	// Build Phase
	function void build ();
		this.gen2drv = new;
		this.mon2scb = new;
		this.gen_handle = new("GENRATOR");
		this.drv_handle = new("DRIVER");
		this.mon_handle = new("MONITOR");
		this.scb_handle = new("SCOREBOARD");
		this.print_log("BUILT!");
	endfunction

	// Connect Phase
	function void connect(virtual sp_ram_intf drv_vif);
		this.drv_vif = drv_vif;
		this.mon_vif = drv_vif;
		this.gen_handle.connect(this.gen2drv, this.generator_done);
		this.drv_handle.connect(this.drv_vif, this.gen2drv, this.generator_done);
		this.mon_handle.connect(this.drv_vif, this.mon2scb, this.mon_done);
		this.scb_handle.connect(this.mon2scb, this.mon_done);
		this.print_log("CONNECTED!");
	endfunction 

	function void print_log(string message);
		$display("%t: [ENV] %s", $time, message);
	endfunction

	// Run Phase
	task run(input integer iter);
		fork
			begin 
				this.gen_handle.run(iter);
			end	
			begin
				this.drv_handle.run();
			end
			begin
				this.mon_handle.run();
			end
			begin
				this.scb_handle.run();
			end
		join_any	
	endtask

endclass 
