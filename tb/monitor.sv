`include "transaction.sv"
class monitor;

/*-------------------------------------------------------------------------------
-- Interface, port, fields
-------------------------------------------------------------------------------*/
	string name;
	mailbox mon2scb;
	sp_ram_pkt mon_pkt;
	event mon_done;
	virtual sp_ram_intf mon_vif;

/*-------------------------------------------------------------------------------
-- Functions
-------------------------------------------------------------------------------*/
	// Constructor
	function new(string name = "monitor");
		this.name = name;
	endfunction

	// Connect Phase
	function void connect(virtual sp_ram_intf mon_vif, mailbox mon2scb, event mon_done);
		this.mon_vif = mon_vif;
		this.mon2scb = mon2scb;
		this.mon_done = mon_done;
		this.print_log("CONNECTED!");
	endfunction 

	// Run Phase
	task run();
		
		sp_ram_pkt mon_seq_pkt;
		forever begin
			this.print_log("Capturing sequence...");
			wait(this.mon_vif.rw == 1'b1);
			this.mon_seq(mon_seq_pkt);
			this.mon2scb.put(mon_seq_pkt);
		    this.print_log("Sending sequence to scoreboard!");
			this.print_log("Done capturing sequence!");
		end		
	endtask

	task capture(ref sp_ram_pkt pkt);
		pkt = new("MON_PKT");
		@(posedge mon_vif.clk);
		pkt.address = this.mon_vif.address;
		pkt.data_in = this.mon_vif.data_in;
		pkt.data_out = this.mon_vif.data_out;
		pkt.rw = this.mon_vif.rw;
		this.print_log("Packet Recieved!");
	endtask

	task mon_seq(ref sp_ram_pkt pkt);		
		integer i = 0;
		sp_ram_pkt mon_pkt;
		while(i < 4) begin
			this.capture(mon_pkt);
			i++;
		end
		pkt = mon_pkt;
	endtask	

	function void print_log(string message);
		$display("%t: [MON] %s", $time, message);
	endfunction


endclass
