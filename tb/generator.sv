`include "transaction.sv"
class genrator;

/*-------------------------------------------------------------------------------
-- Interface, port, fields
-------------------------------------------------------------------------------*/
	mailbox gen2drv;
	event genrator_done;
	string name;
	logic [80:0] seq_buf[];
	integer i=0,j=0;

/*-------------------------------------------------------------------------------
-- Functions
-------------------------------------------------------------------------------*/
	// Constructor
	function new(string name = "name");
		this.name = name;
	endfunction

	// Connect Phase
	function void connect(mailbox gen2drv, event genrator_done);
		this.gen2drv = gen2drv;
		this.genrator_done = genrator_done;
		this.print_log("CONNECTED!");
	endfunction

	// Run Phase 
	task run(input integer iter);
		sp_ram_pkt gen_pkt[$];
		this.print_log($sformatf("Running %d interations", iter));
		repeat(iter) begin
			// gen_pkt.randomize();
			this.gen_seq(gen_pkt);			
			foreach(gen_pkt[i]) begin
				this.print_log("Waiting fot Driver...");
				@(this.genrator_done);
				this.print_log("Done waiting for driver!");
				this.gen2drv.put(gen_pkt[i]);
				this.print_log("Sending Item...");
				->this.genrator_done;
				this.print_log("Done sending packet!");
			end
			gen_pkt.delete();
		end	
	endtask

	task gen_seq(ref sp_ram_pkt pkts[$]);
		sp_ram_pkt gen_pkt, seq_pkt;
		gen_pkt = new("GEN_PKT");
		gen_pkt.randomize();
		seq_pkt = new("SEQ_PKT");
		// Get Random data
		seq_pkt.address = gen_pkt.address;
		seq_pkt.data_in = gen_pkt.data_in;
		// Write Frame
		seq_pkt.rw = 1'b1;
		pkts.push_back(seq_pkt);
		seq_pkt = new("SEQ_PKT");
		// Get Random data
		seq_pkt.address = gen_pkt.address;
		seq_pkt.data_in = gen_pkt.data_in;
		// Write Frame
		seq_pkt.rw = 1'b1;
		pkts.push_back(seq_pkt);
		seq_pkt = new("SEQ_PKT");
		// Get Random data
		seq_pkt.address = gen_pkt.address;
		seq_pkt.data_in = gen_pkt.data_in;
		// Read Frame
		seq_pkt.rw = 1'b0;
		pkts.push_back(seq_pkt);
		seq_pkt = new("SEQ_PKT");
		// Get Random data
		seq_pkt.address = gen_pkt.address;
		seq_pkt.data_in = gen_pkt.data_in;
		// Read Frame
		seq_pkt.rw = 1'b0;
		pkts.push_back(seq_pkt);
		for (int i = 0; i < pkts.size(); i++) begin
			pkts[i].print();
		end
	endtask 

	// Logger
	function void print_log(string message);
		$display("%t: [GEN] %s", $time, message);
	endfunction

endclass
