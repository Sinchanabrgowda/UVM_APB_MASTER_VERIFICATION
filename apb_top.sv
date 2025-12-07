
`include "uvm_macros.svh"
`include "apb_pkg.sv"
`include "apb_interface.sv"
`include "design.sv"

module top;
  bit PCLK;
  logic PRESETn;
  always #5 PCLK = ~PCLK;
  
  import apb_pkg::*;
  import uvm_pkg::*;
  
  initial begin
    PRESETn = 1'b0;
    #10 PRESETn = 1'b1;
    #100 PRESETn = 1'b0;
    #45 PRESETn = 1'b1;
  end
  
  apb_inf intf(PCLK,PRESETn);
  
 apb_master  #(.ADDR_WIDTH(8),.DATA_WIDTH(32)) dut (.PRESETn(PRESETn),.PCLK(PCLK),.PADDR(intf.PADDR),.PSEL(intf.PSEL),.PENABLE(intf.PENABLE),.PWRITE(intf.PWRITE),.PWDATA(intf.PWDATA),.PSTRB(intf.PSTRB),.PRDATA(intf.PRDATA),.PREADY(intf.PREADY),.PSLVERR(intf.PSLVERR),.transfer(intf.transfer),.write_read(intf.write_read),.addr_in(intf.addr_in),.wdata_in(intf.wdata_in),.strb_in(intf.strb_in),.rdata_out(intf.rdata_out),.transfer_done(intf.transfer_done),.error(intf.error));

  
  initial begin
    // set interface from top 
    uvm_config_db#(virtual apb_inf)::set(uvm_root::get(),"*","vif",intf);

    
    // set events from top
//     uvm_config_db#(event)::set(uvm_root::get(),"*","event1",active_monitor_trigger);
//     uvm_config_db#(event)::set(uvm_root::get(),"*","event2",passive_monitor_trigger);
    
    $dumpfile("dump.vcd");
    $dumpvars;
  end
  initial begin
    run_test("apb_test_regression");
    #100 $finish;
  end
endmodule
