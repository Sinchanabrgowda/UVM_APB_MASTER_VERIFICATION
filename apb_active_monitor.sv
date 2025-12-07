
class apb_master_active_monitor extends uvm_monitor;
  `uvm_component_utils(apb_master_active_monitor)
  
  virtual apb_inf vif;
  
  apb_master_seq_item act_item;
  uvm_analysis_port #(apb_master_seq_item) active_item_port;
  
  function new(string name = "apb_master_active_monitor", uvm_component parent);
    super.new(name, parent);
    active_item_port = new("active_item_port", this);
    act_item = new();
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
     if(!uvm_config_db#(virtual apb_inf)::get(this, "", "vif", vif))
`uvm_fatal("NO_VIF",{"virtual interface must be set for: ",get_full_name()});
  endfunction
  
  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    repeat(3)@( vif.apb_active_monitor_cb); 
    forever begin
      #0;
     // if (vif.PRESETn && vif.PSEL == 1 && vif.PENABLE == 0) begin
        
      act_item = apb_master_seq_item::type_id::create("act_item", this);
      act_item.transfer = vif.apb_active_monitor_cb.transfer;
      act_item.write_read = vif.apb_active_monitor_cb.write_read;
      act_item.addr_in = vif.apb_active_monitor_cb.addr_in;
      act_item.wdata_in = vif.apb_active_monitor_cb.wdata_in;
      act_item.strb_in = vif.apb_active_monitor_cb.strb_in;
 
       act_item.PRDATA = vif.apb_active_monitor_cb.PRDATA;
      act_item.PSLVERR = vif.apb_active_monitor_cb.PSLVERR;
      act_item.PREADY = vif.apb_active_monitor_cb.PREADY;
      
//       if (vif.apb_active_monitor_cb.PREADY == 1'b1) begin
//         `uvm_info("ACT_MON", $sformatf("*** PREADY DETECTED=%0b @%0t ***", 
//                  vif.apb_active_monitor_cb.PREADY, $time), UVM_MEDIUM);
//       end
      
        $display("ACTIVE MONITOR RECEIVES @%0t",$time);
      act_item.print();
       active_item_port.write(act_item);
        @(vif.apb_active_monitor_cb);
   //   end
    end
  endtask
  
endclass




