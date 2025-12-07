class apb_master_driver extends uvm_driver #(apb_master_seq_item);
  `uvm_component_utils(apb_master_driver)
  
  virtual apb_inf vif;
  
  function new(string name = "apb_master_driver", uvm_component parent);
    super.new(name, parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
     if(!uvm_config_db#(virtual apb_inf)::get(this, "", "vif", vif))
`uvm_fatal("NO_VIF",{"virtual interface must be set for: ",get_full_name()});
  endfunction
  
  task run_phase(uvm_phase phase);
    super.run_phase(phase);
    repeat(2)@(vif.apb_driver_cb);
    forever begin
      seq_item_port.get_next_item(req);
      drive();
      seq_item_port.item_done();
       @( vif.apb_driver_cb);
    end
  endtask
  

 
task drive();
  // Drive all zeros during reset
  if (!vif.PRESETn) begin
    vif.apb_driver_cb.transfer <= 0;
    vif.apb_driver_cb.write_read <= 0;
    vif.apb_driver_cb.addr_in <= 0;
    vif.apb_driver_cb.wdata_in <= 0;
    vif.apb_driver_cb.strb_in <= 0;
    vif.apb_driver_cb.PRDATA <= 0;
    vif.apb_driver_cb.PSLVERR <= 0;
    return; 
  end

  // Wait for reset release
  wait(vif.PRESETn === 1);

  // === IDLE PHASE: transfer=1, drive ALL signals ===
//  @(posedge vif.apb_driver_cb);
  $display("drving started at %0t", $time);
  vif.apb_driver_cb.transfer <= req.transfer;
  vif.apb_driver_cb.write_read <= req.write_read;
  vif.apb_driver_cb.addr_in <= req.addr_in;
  vif.apb_driver_cb.wdata_in <= req.wdata_in;
  vif.apb_driver_cb.strb_in <= req.strb_in;
  
  vif.apb_driver_cb.PREADY <= req.PREADY;
  vif.apb_driver_cb.PRDATA <= req.PRDATA;
  vif.apb_driver_cb.PSLVERR <= req.PSLVERR;
  $display("driving in idle phase ",$time);
    req.print();
  // === SETUP PHASE: Just wait 1 cycle ===
  @( vif.apb_driver_cb);
   vif.apb_driver_cb.transfer <= req.transfer;
  vif.apb_driver_cb.write_read <= req.write_read;
  vif.apb_driver_cb.addr_in <= req.addr_in;
  vif.apb_driver_cb.wdata_in <= req.wdata_in;
  vif.apb_driver_cb.strb_in <= req.strb_in;
//   vif.apb_driver_cb.PRDATA <= req.PRDATA;
//   vif.apb_driver_cb.PSLVERR <= req.PSLVERR;
  $display("driver in setup at %0t", $time); 
  req.print();
   @( vif.apb_driver_cb);

  // === ACCESS PHASE: do-while handles ALL wait states ===
  do begin
    
    req.addr_in.rand_mode(0);
    req.wdata_in.rand_mode(0);
    req.strb_in.rand_mode(0);
    req.write_read.rand_mode(0);
    req.transfer.rand_mode(0);
    // Re-randomize only PREADY and PSLVERR
    req.randomize() with {
      PREADY inside {0,1};
      PSLVERR inside {0,1};
    };

    // Drive PREADY and PSLVERR (keep other signals stable)
    vif.apb_driver_cb.PREADY <= req.PREADY;
    vif.apb_driver_cb.PSLVERR <= req.PSLVERR;

    `uvm_info(get_type_name(), $sformatf("DRIVER: PREADY=%0b at %0t", req.PREADY, $time), UVM_LOW);
    req.print();

  end while (req.PREADY == 1'b0);  // Loop until PREADY=1

  $display("DRIVER: Transaction COMPLETE at %0t" ,$time);
 
endtask


endclass

 
