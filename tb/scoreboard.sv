`include "transaction.sv"

class scoreboard;

/*-------------------------------------------------------------------------------
-- Interface, port, fields
-------------------------------------------------------------------------------*/
	string name;
	mailbox mon2scb;
	sp_ram_pkt sco_pkt;
	event mon_done;
/*-------------------------------------------------------------------------------
-- Functions
-------------------------------------------------------------------------------*/
	// Constructor
	function new(string name = "scoreboard");
		this.name = name;
	endfunction

	// Connect Phase
	function void connect(mailbox mon2scb, event mon_done);
		this.mon2scb = mon2scb;
		this.mon_done = mon_done;
		this.print_log("CONNECTED!");
	endfunction 

	// Run Phase
	task run();
		// sp_ram_pkt sco_pkt;
		forever begin
			sco_pkt = new("SBD_PKT");
			this.print_log("Waiting for packets...");
			this.mon2scb.get(sco_pkt);
			this.print_log("Comapring packets...");
			this.comapre(sco_pkt);
			this.print_log("Done comparing!");
		end		
	endtask
		
	task comapre(ref sp_ram_pkt pkt);
		this.print_log($sformatf("Address : 0x%x", pkt.address));
		this.print_log($sformatf("Data In : 0x%x", pkt.data_in));
		this.print_log($sformatf("Data Out: 0x%x", pkt.data_out));
		if (pkt.data_in == pkt.data_out) begin
			this.print_log("PASS!");
		end else begin
			this.print_log("FAIL!");
		end
	endtask 

	function void print_log(string message);
		$display("%t: [SBD] %s", $time, message);
	endfunction

endclass
