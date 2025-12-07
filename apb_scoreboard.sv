`uvm_analysis_imp_decl(_active_monitor)
`uvm_analysis_imp_decl(_passive_monitor)

class apb_master_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(apb_master_scoreboard)

  virtual apb_inf vif;
  uvm_analysis_imp_active_monitor #(apb_master_seq_item, apb_master_scoreboard) item_collected_export_active;
  uvm_analysis_imp_passive_monitor #(apb_master_seq_item, apb_master_scoreboard)item_collected_export_passive;

  apb_master_seq_item active_monitor_queue[$];
  apb_master_seq_item passive_monitor_queue[$];

  int MATCH = 0;
  int MISMATCH = 0;

  typedef enum {IDLE, SETUP, ACCESS} apb_fsm_t;
  apb_fsm_t state = IDLE;     // Current state for comparison
  apb_fsm_t next_state;       // Next state (computed but not used for compare)

  bit        expected_PSEL;
  bit        expected_PENABLE;
  bit        expected_PWRITE;
  bit [`ADDR_WIDTH-1:0] expected_PADDR;
  bit [`DATA_WIDTH-1:0] expected_PWDATA;
  bit [`DATA_WIDTH/8-1:0] expected_PSTRB;
  bit [`DATA_WIDTH-1:0] expected_rdata_out;
  bit        expected_transfer_done;
  bit        expected_error;
  bit        expected_PREADY;

  function new(string name="apb_master_scoreboard", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual apb_inf)::get(this,"","vif",vif))
      `uvm_info(get_type_name(), "VIF not found (ok if unused).", UVM_LOW);
    item_collected_export_active  = new("item_collected_export_active", this);
    item_collected_export_passive = new("item_collected_export_passive", this);
    expected_PSEL =0;
    expected_PENABLE = 0;
    expected_PWRITE = 0;
    expected_PADDR = 0;
    expected_PWDATA = 0;
    expected_PSTRB = 0;
    expected_rdata_out = 0;
    expected_transfer_done = 0;
    expected_error = 0;
    expected_PREADY = 0;
  endfunction

  virtual function void write_active_monitor(apb_master_seq_item pkt);
    active_monitor_queue.push_back(pkt);
  endfunction

  virtual function void write_passive_monitor(apb_master_seq_item pkt);
    passive_monitor_queue.push_back(pkt);
  endfunction

  virtual task run_phase(uvm_phase phase);
    apb_master_seq_item in_pkt, dut_pkt;
    forever begin
      wait(active_monitor_queue.size() > 0 && passive_monitor_queue.size() > 0);
      in_pkt  = active_monitor_queue.pop_front();
      dut_pkt = passive_monitor_queue.pop_front();

      // 1. COMPUTE EXPECTED using CURRENT STATE
      compute_expected(in_pkt);
      
      // 2. COMPARE using CURRENT STATE values
      compare_all_fields(dut_pkt);
      
      // 3. THEN update state for NEXT cycle
      update_state(in_pkt);
    end
  endtask

  // COMPUTE EXPECTED values for CURRENT state
  task compute_expected(input apb_master_seq_item in_pkt);
    case (state)
      IDLE: begin
        expected_PSEL = 1'b0;      // Your IDLE: transfer=1
        expected_PENABLE = 1'b0;
        expected_PWRITE = in_pkt.write_read;
        expected_PADDR = in_pkt.addr_in;
        expected_PWDATA = in_pkt.wdata_in;
        expected_PSTRB = in_pkt.strb_in;
        expected_transfer_done = 1'b0;
        expected_error = 1'b0;
      end

      SETUP: begin
        expected_PSEL = 1'b1;
        expected_PENABLE = 1'b0;
        expected_PWRITE = in_pkt.write_read;
        expected_PADDR = in_pkt.addr_in;
        expected_PWDATA = in_pkt.wdata_in;
        expected_PSTRB = in_pkt.strb_in;
        expected_transfer_done = 1'b0;
        expected_error = 1'b0;
      end

      ACCESS: begin
        expected_PSEL = 1'b1;
        expected_PENABLE = 1'b1;
        expected_PWRITE = in_pkt.write_read;
        expected_PADDR = in_pkt.addr_in;
        expected_PWDATA = in_pkt.wdata_in;
        expected_PSTRB = in_pkt.strb_in;
        expected_PREADY = in_pkt.PREADY;
        expected_error = in_pkt.PSLVERR;
        expected_transfer_done = in_pkt.PREADY;
        if (!in_pkt.write_read) expected_rdata_out = in_pkt.PRDATA;
      end
    endcase
  endtask

  // UPDATE STATE for NEXT cycle (AFTER comparison)
  task update_state(input apb_master_seq_item in_pkt);
    case (state)
      IDLE:  if (in_pkt.transfer == 1'b1) state = SETUP;
      SETUP: state = ACCESS;
      ACCESS: if (in_pkt.PREADY == 1'b1) state = IDLE;
    endcase
  endtask

  // COMPARE using CURRENT STATE expected values
  task compare_all_fields(apb_master_seq_item dut_pkt);
    string state_str;
    case(state)
      IDLE:   state_str = "IDLE";
      SETUP:  state_str = "SETUP";
      ACCESS: state_str = "ACCESS";
      default: state_str = "UNKNOWN";
    endcase

    `uvm_info("APB_SCB", $sformatf("=== %s @ %0t ===", state_str, $time), UVM_LOW);

    // All your existing comparisons with state_str...
    if (expected_PSEL === dut_pkt.PSEL) begin
      MATCH++; `uvm_info("APB_SCB", $sformatf("%s: PSEL MATCH exp=%0b act=%0b", 
                state_str, expected_PSEL, dut_pkt.PSEL), UVM_LOW);
    end else begin
      MISMATCH++; `uvm_error("APB_SCB", $sformatf("%s: PSEL FAIL exp=%0b act=%0b", 
                state_str, expected_PSEL, dut_pkt.PSEL));
    end

    if (expected_PENABLE === dut_pkt.PENABLE) begin
      MATCH++; `uvm_info("APB_SCB", $sformatf("%s: PENABLE MATCH exp=%0b act=%0b", 
                state_str, expected_PENABLE, dut_pkt.PENABLE), UVM_LOW);
    end else begin
      MISMATCH++; `uvm_error("APB_SCB", $sformatf("%s: PENABLE FAIL exp=%0b act=%0b", 
                state_str, expected_PENABLE, dut_pkt.PENABLE));
    end

    if (expected_PWRITE === dut_pkt.PWRITE) begin
      MATCH++; `uvm_info("APB_SCB", $sformatf("%s: PWRITE MATCH exp=%0b act=%0b", 
                state_str, expected_PWRITE, dut_pkt.PWRITE), UVM_LOW);
    end else begin
      MISMATCH++; `uvm_error("APB_SCB", $sformatf("%s: PWRITE FAIL exp=%0b act=%0b", 
                state_str, expected_PWRITE, dut_pkt.PWRITE));
    end

    if (expected_PADDR === dut_pkt.PADDR) begin
      MATCH++; `uvm_info("APB_SCB", $sformatf("%s: PADDR MATCH exp=%0h act=%0h", 
                state_str, expected_PADDR, dut_pkt.PADDR), UVM_LOW);
    end else begin
      MISMATCH++; `uvm_error("APB_SCB", $sformatf("%s: PADDR FAIL exp=%0h act=%0h", 
                state_str, expected_PADDR, dut_pkt.PADDR));
    end

    if (expected_PWDATA === dut_pkt.PWDATA) begin
      MATCH++; `uvm_info("APB_SCB", $sformatf("%s: PWDATA MATCH exp=%0h act=%0h", 
                state_str, expected_PWDATA, dut_pkt.PWDATA), UVM_LOW);
    end else begin
      MISMATCH++; `uvm_error("APB_SCB", $sformatf("%s: PWDATA FAIL exp=%0h act=%0h", 
                state_str, expected_PWDATA, dut_pkt.PWDATA));
    end

    if (expected_PSTRB === dut_pkt.PSTRB) begin
      MATCH++; `uvm_info("APB_SCB", $sformatf("%s: PSTRB MATCH exp=%0h act=%0h", 
                state_str, expected_PSTRB, dut_pkt.PSTRB), UVM_LOW);
    end else begin
      MISMATCH++; `uvm_error("APB_SCB", $sformatf("%s: PSTRB FAIL exp=%0h act=%0h", 
                state_str, expected_PSTRB, dut_pkt.PSTRB));
    end

    if (expected_rdata_out === dut_pkt.rdata_out) begin
      MATCH++; `uvm_info("APB_SCB", $sformatf("%s: RDATA MATCH exp=%0h act=%0h", 
                state_str, expected_rdata_out, dut_pkt.rdata_out), UVM_LOW);
    end else begin
      MISMATCH++; `uvm_error("APB_SCB", $sformatf("%s: RDATA FAIL exp=%0h act=%0h", 
                state_str, expected_rdata_out, dut_pkt.rdata_out));
    end

    if (expected_transfer_done === dut_pkt.transfer_done) begin
      MATCH++; `uvm_info("APB_SCB", $sformatf("%s: DONE MATCH exp=%0b act=%0b", 
                state_str, expected_transfer_done, dut_pkt.transfer_done), UVM_LOW);
    end else begin
      MISMATCH++; `uvm_error("APB_SCB", $sformatf("%s: DONE FAIL exp=%0b act=%0b", 
                state_str, expected_transfer_done, dut_pkt.transfer_done));
    end

    if (expected_error === dut_pkt.error) begin
      MATCH++; `uvm_info("APB_SCB", $sformatf("%s: ERROR MATCH exp=%0b act=%0b", 
                state_str, expected_error, dut_pkt.error), UVM_LOW);
    end else begin
      MISMATCH++; `uvm_error("APB_SCB", $sformatf("%s: ERROR FAIL exp=%0b act=%0b", 
                state_str, expected_error, dut_pkt.error));
    end

    `uvm_info("APB_SCB", $sformatf("%s SUMMARY: MATCH=%0d MISMATCH=%0d", 
              state_str, MATCH, MISMATCH), UVM_MEDIUM);
  endtask

  function void report_phase(uvm_phase phase);
    `uvm_info("APB_SCB", $sformatf("FINAL: MATCH=%0d MISMATCH=%0d", MATCH, MISMATCH), UVM_LOW);
  endfunction
endclass

