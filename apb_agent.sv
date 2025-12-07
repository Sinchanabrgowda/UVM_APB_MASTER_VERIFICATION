class apb_master_agent extends uvm_agent;
  
  `uvm_component_utils(apb_master_agent)
  
   apb_master_driver driver;
   apb_master_sequencer sequencer;
   apb_master_active_monitor active_monitor;
   apb_master_passive_monitor passive_monitor;
  
  function new(string name="apb_master_agent",uvm_component parent=null);
    super.new(name,parent);
  endfunction
  
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    assert(uvm_config_db#(uvm_active_passive_enum)::get(this,"","is_active",is_active));
    if(get_is_active()==UVM_ACTIVE)
      begin
        driver = apb_master_driver::type_id::create("driver",this);
        sequencer = apb_master_sequencer::type_id::create("sequencer",this);
        active_monitor = apb_master_active_monitor::type_id::create("active_monitor",this);
      end
      else begin
        passive_monitor = apb_master_passive_monitor::type_id::create("passive_monitor",this);
      end
    
  endfunction
  
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if(get_is_active()==UVM_ACTIVE)
      driver.seq_item_port.connect(sequencer.seq_item_export);
  endfunction
endclass
