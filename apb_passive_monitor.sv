class apb_master_passive_monitor extends uvm_monitor;
  `uvm_component_utils(apb_master_passive_monitor)
  
  virtual apb_inf vif;
  apb_master_seq_item pass_item;
  uvm_analysis_port #(apb_master_seq_item) passive_item_port;
  
  function new(string name = "apb_master_passive_monitor", uvm_component parent);
    super.new(name, parent);
    passive_item_port = new("passive_item_port", this);
    pass_item = new();
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
     if(!uvm_config_db#(virtual apb_inf)::get(this, "", "vif", vif))
`uvm_fatal("NO_VIF",{"virtual interface must be set for: ",get_full_name()});
  endfunction
  
  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    repeat(3)@(vif.apb_active_monitor_cb);
    forever begin
   // @( vif.apb_passive_monitor_cb);
//        if (vif.PSEL == 1 && vif.PENABLE == 1) begin
      #0;
      pass_item = apb_master_seq_item::type_id::create("pass_item", this);
      pass_item.PSEL = vif.apb_passive_monitor_cb.PSEL;
      pass_item.PADDR = vif.apb_passive_monitor_cb.PADDR;  
      pass_item.PWRITE = vif.apb_passive_monitor_cb.PWRITE;
      pass_item.PWDATA = vif.apb_passive_monitor_cb.PWDATA;
      pass_item.PSTRB = vif.apb_passive_monitor_cb.PSTRB;
      
      pass_item.PENABLE = vif.apb_passive_monitor_cb.PENABLE;
     // pass_item.PREADY = vif.apb_passive_monitor_cb.PREADY;
      pass_item.rdata_out = vif.apb_passive_monitor_cb.rdata_out;
      pass_item.transfer_done = vif.apb_passive_monitor_cb.transfer_done;
      pass_item.error = vif.apb_passive_monitor_cb.error;
      
      pass_item.transfer = vif.apb_passive_monitor_cb.transfer;
      pass_item.write_read = vif.apb_passive_monitor_cb.write_read;
      pass_item.addr_in = vif.apb_passive_monitor_cb.addr_in;
      pass_item.wdata_in = vif.apb_passive_monitor_cb.wdata_in;
      pass_item.strb_in = vif.apb_passive_monitor_cb.strb_in;
 
      pass_item.PRDATA = vif.apb_passive_monitor_cb.PRDATA;
      pass_item.PSLVERR = vif.apb_passive_monitor_cb.PSLVERR;
      pass_item.PREADY = vif.apb_passive_monitor_cb.PREADY;
	  
      $display("PASSIVE MONITOR RECEIVES @%0t",$time);
      pass_item.print();
      
      passive_item_port.write(pass_item);
      @(vif.apb_passive_monitor_cb);
   // end
    end
  endtask
  
endclass


