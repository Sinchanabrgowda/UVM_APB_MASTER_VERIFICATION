`uvm_analysis_imp_decl(_pas_mon)

class apb_master_subscriber extends uvm_subscriber #(apb_master_seq_item);

  `uvm_component_utils(apb_master_subscriber)

  uvm_analysis_imp_pas_mon #(apb_master_seq_item, apb_master_subscriber) passive_monitor_export;

  apb_master_seq_item act_item;
  apb_master_seq_item pas_item;

  real active_cov, passive_cov;

  covergroup act_mon_cov;

    CP_PRDATA : coverpoint act_item.PRDATA {
      bins all_vals[] = {[0:(2**`DATA_WIDTH-1)-1]};
    }

    CP_PREADY : coverpoint act_item.PREADY {
      bins pready_vals[] = {0,1};
    }

    CP_PSLVERR : coverpoint act_item.PSLVERR {
      bins slverr_vals[] = {0,1};
    }

    CP_TRANSFER : coverpoint act_item.transfer {
      bins transfer_vals[] = {0,1};
    }

    CP_WRITE_READ : coverpoint act_item.write_read {
      bins wr_vals[] = {0,1};
    }

    CP_ADDR_IN : coverpoint act_item.addr_in {
      bins addr_vals[] = {[0:(2**`ADDR_WIDTH-1)-1]};
    }

    CP_WDATA_IN : coverpoint act_item.wdata_in {
      bins wdata_vals[] = {[0:`DATA_WIDTH-1]};
    }

    CP_STRB_IN : coverpoint act_item.strb_in {
      bins strobe_vals[] = {[0:15]};
    }
    
    CP_WRITE_READ_X_ADDR_IN : cross CP_WRITE_READ, CP_ADDR_IN;
    CP_WRITE_READ_X_TRANSFER : cross CP_WRITE_READ, CP_TRANSFER;
    CP_WDATA_IN_X_WRITE_READ : cross CP_WDATA_IN, CP_WRITE_READ;


  endgroup

  covergroup pas_mon_cov;
    CP_PADDR : coverpoint pas_item.PADDR {
      bins addr_vals[] = {[0:`ADDR_WIDTH-1]};
    }

    CP_PSEL : coverpoint pas_item.PSEL {
      bins psel_vals[] = {0,1};
    }

    CP_PENABLE : coverpoint pas_item.PENABLE {
      bins penable_vals[] = {0,1};
    }

    CP_PWRITE : coverpoint pas_item.PWRITE {
      bins pwrite_vals[] = {0,1};
    }

    CP_PWDATA : coverpoint pas_item.PWDATA {
      bins pwdata_vals[] = {[0:(2**`DATA_WIDTH-1)-1]};
    }

    CP_PSTRB : coverpoint pas_item.PSTRB {
      bins strobe_vals[] = {[0:15]};
    }

    CP_RDATA_OUT : coverpoint pas_item.rdata_out {
      bins rdata_vals[] = {[0:(2**`DATA_WIDTH-1)-1]};
    }

    CP_TRANSFER_DONE : coverpoint pas_item.transfer_done {
      bins td_vals[] = {0,1};
    }

    CP_ERROR : coverpoint pas_item.error {
      bins err_vals[] = {0,1};
    }
    
    CP_PWRITE_X_PWDATA : cross CP_PWRITE, CP_PWDATA;
    CP_PADDR_X_PWRITE : cross CP_PADDR, CP_PWRITE;


  endgroup

  function new(string name="apb_master_subscriber", uvm_component parent );
    super.new(name, parent);
    act_item = new("act_item");
    pas_item = new("pas_item");
    act_mon_cov = new();
    pas_mon_cov = new();
    passive_monitor_export = new("passive_monitor_export", this);
  endfunction

  function void write(apb_master_seq_item t);
    act_item = t;
    act_mon_cov.sample();
  endfunction

  function void write_pas_mon(apb_master_seq_item t);
    pas_item = t;
    pas_mon_cov.sample();
  endfunction

  function void extract_phase(uvm_phase phase);
    active_cov  = act_mon_cov.get_coverage();
    passive_cov = pas_mon_cov.get_coverage();
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info(get_name(),
              $sformatf("[ACTIVE ] Coverage = %0.2f%%", active_cov),
              UVM_MEDIUM)
    `uvm_info(get_name(),
              $sformatf("[PASSIVE] Coverage = %0.2f%%", passive_cov),
              UVM_MEDIUM)
  endfunction

endclass

