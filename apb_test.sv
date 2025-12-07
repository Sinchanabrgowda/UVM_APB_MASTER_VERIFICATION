class apb_master_test extends uvm_test;
  `uvm_component_utils(apb_master_test);
  apb_master_environment env;
  apb_master_sequence seq;
  
  function new(string name="apb_master_test",uvm_component parent=null);
    super.new(name,parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = apb_master_environment::type_id::create("env",this);
  endfunction
  
  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    phase.raise_objection(this);
    seq = apb_master_sequence::type_id::create("seq",this);
    seq.start(env.active_agent.sequencer);
    phase.drop_objection(this);
    `uvm_info(get_full_name,"End of test case: apb_master_test",UVM_LOW);
  endtask
  
endclass

//write_test
class apb_test_write extends uvm_test;
  `uvm_component_utils(apb_test_write)
  apb_master_environment  env;
  apb_master_sequence_write seq_write;

  function new(string name="apb_test_write", uvm_component parent=null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = apb_master_environment ::type_id::create("env", this);
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    phase.raise_objection(this);

    seq_write = apb_master_sequence_write::type_id::create("seq_write", this);
    seq_write.start(env.active_agent.sequencer);

    phase.drop_objection(this);
    `uvm_info(get_full_name(),"End of test case: apb_test_write", UVM_LOW)
  endtask
endclass


//read_test
class apb_test_read extends uvm_test;
  `uvm_component_utils(apb_test_read)
  apb_master_environment  env;
  apb_master_sequence_read seq_read;

  function new(string name="apb_test_read", uvm_component parent=null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = apb_master_environment ::type_id::create("env", this);
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    phase.raise_objection(this);

    seq_read = apb_master_sequence_read::type_id::create("seq_read", this);
    seq_read.start(env.active_agent.sequencer);

    phase.drop_objection(this);
    `uvm_info(get_full_name(),"End of test case: apb_test_read", UVM_LOW)
  endtask
endclass


//writr_Read
class apb_test_write_read extends uvm_test;
  `uvm_component_utils(apb_test_write_read)
  apb_master_environment  env;
  apb_master_sequence_write_read seq_wr_rd;

  function new(string name="apb_test_write_read", uvm_component parent=null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = apb_master_environment ::type_id::create("env", this);
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    phase.raise_objection(this);

    seq_wr_rd = apb_master_sequence_write_read::type_id::create("seq_wr_rd", this);
    seq_wr_rd.start(env.active_agent.sequencer);

    phase.drop_objection(this);
    `uvm_info(get_full_name(),"End test: apb_test_write_read", UVM_LOW)
  endtask
endclass

//toggle transfer
class apb_test_toggle_transfer extends uvm_test;
  `uvm_component_utils(apb_test_toggle_transfer)
  apb_master_environment  env;
  apb_master_sequence_toggle_transfer seq_tgl;

  function new(string name="apb_test_toggle_transfer", uvm_component parent=null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = apb_master_environment ::type_id::create("env", this);
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    phase.raise_objection(this);

    seq_tgl = apb_master_sequence_toggle_transfer::type_id::create("seq_tgl", this);
    seq_tgl.start(env.active_agent.sequencer);

    phase.drop_objection(this);
    `uvm_info(get_full_name(),"End test: apb_test_toggle_transfer", UVM_LOW)
  endtask
endclass

//slverr
class apb_test_error_pslverr extends uvm_test;
  `uvm_component_utils(apb_test_error_pslverr)
  apb_master_environment  env;
  apb_master_sequence_error_pslverr seq_err;

  function new(string name="apb_test_error_pslverr", uvm_component parent=null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = apb_master_environment ::type_id::create("env", this);
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    phase.raise_objection(this);

    seq_err = apb_master_sequence_error_pslverr::type_id::create("seq_err", this);
    seq_err.start(env.active_agent.sequencer);

    phase.drop_objection(this);
    `uvm_info(get_full_name(),"End test: apb_test_error_pslverr", UVM_LOW)
  endtask
endclass

/*error_in write
class apb_test_error_in_write extends uvm_test;
  `uvm_component_utils(apb_test_error_in_write)
  apb_master_environment  env;
  apb_master_sequence_error_in_write seq_err_write;

  function new(string name="apb_test_error_in_write", uvm_component parent=null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = apb_master_environment ::type_id::create("env", this);
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    phase.raise_objection(this);

    seq_err_write = apb_master_sequence_error_in_write::type_id::create("seq_err_write", this);
    seq_err_write.start(env.active_agent.sequencer);

    phase.drop_objection(this);
    `uvm_info(get_full_name(),"End test: apb_test_error_in_write", UVM_LOW)
  endtask
endclass

*/

class apb_test_no_pready extends uvm_test;
  `uvm_component_utils(apb_test_no_pready)
  apb_master_environment  env;
  apb_master_sequence_pready seq_pready;

  function new(string name="apb_test_no_pready", uvm_component parent=null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = apb_master_environment ::type_id::create("env", this);
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    phase.raise_objection(this);

    seq_pready = apb_master_sequence_pready::type_id::create("seq_pready", this);
    seq_pready.start(env.active_agent.sequencer);

    phase.drop_objection(this);
    `uvm_info(get_full_name(),"End test: apb_test_no_pready", UVM_LOW)
  endtask
endclass


//regreesiom
class apb_test_regression extends uvm_test;
  `uvm_component_utils(apb_test_regression)
  apb_master_environment  env;
  apb_master_regression_seq seq;

  function new(string name="apb_test_regression", uvm_component parent=null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = apb_master_environment ::type_id::create("env", this);
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    phase.raise_objection(this);

    seq = apb_master_regression_seq::type_id::create("seq", this);
    seq.start(env.active_agent.sequencer);

    phase.drop_objection(this);
    `uvm_info(get_full_name(),"End test: apb_test_regression", UVM_LOW)
  endtask
endclass
