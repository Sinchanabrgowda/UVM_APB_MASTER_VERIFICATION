interface apb_inf(input logic PCLK, PRESETn);

   //master inputs from slave
  logic [`DATA_WIDTH-1:0] PRDATA;      
    logic PREADY;      
    logic PSLVERR;  
  //master inputs from axi
    logic transfer;    
    logic write_read;  
  logic [`ADDR_WIDTH-1:0] addr_in;    
  logic [`DATA_WIDTH-1:0] wdata_in;   
  logic [`DATA_WIDTH/8-1:0] strb_in;    

  
  //master outputs to slave
  logic [`ADDR_WIDTH-1:0] PADDR;         
    logic PSEL;           
    logic PENABLE;        
    logic PWRITE;         
  logic [`DATA_WIDTH-1:0] PWDATA;         
  logic [`DATA_WIDTH/8-1:0] PSTRB; 
  //master outputs to axi
  logic [`DATA_WIDTH-1:0] rdata_out;       
    logic transfer_done;  
    logic error;      


clocking apb_driver_cb @(posedge PCLK);
  default input #0 output #0;
  output PRDATA;
  output PREADY;
  output PSLVERR;
  output transfer;
  output write_read;
  output addr_in;
  output wdata_in;
  output strb_in;
endclocking

clocking apb_active_monitor_cb @(posedge PCLK);
  default input #0 output #0;
  input PRDATA;
  input PREADY;
  input PSLVERR;
  input transfer;
  input write_read;
  input addr_in;
  input wdata_in;
  input strb_in;
endclocking
  
clocking apb_passive_monitor_cb @(posedge PCLK); 
  default input #0 output #0;
  input PADDR;
  input PSEL;
  input PENABLE;
  input PWRITE;
  input PWDATA;
  input PSTRB;
  input rdata_out;
  input transfer_done;
  input error;
  
  output PRDATA;
  output PREADY;
  output PSLVERR;
  output transfer;
  output write_read;
  output addr_in;
  output wdata_in;
  output strb_in;
endclocking
  
modport DRIVER(clocking apb_driver_cb);
modport ACTIVE_MONITOR(clocking apb_active_monitor_cb);
modport PASSIVE_MONITOR(clocking apb_passive_monitor_cb);



//assertions
  
typedef enum {IDLE, SETUP, ACCESS} apb_state_e;
apb_state_e state, next_state;

  //idel -> transfet
property idle_transfer_high;
  @(posedge PCLK) disable iff (!PRESETn)
    (state == IDLE) |-> (transfer == 1);
endproperty
assert property (idle_transfer_high)
  else $error("APB_ERROR: idle_transfer_high FAILED");


// setup -> access
property setup_to_access;
  @(posedge PCLK) disable iff (!PRESETn)
    (state == SETUP) |-> (next_state == ACCESS);
endproperty
assert property (setup_to_access)
  else $error("APB_ERROR: setup_to_access FAILED");


//(PREADY=0) -> control signals stable
property access_signals_stable;
  @(posedge PCLK) disable iff (!PRESETn)
    (state == ACCESS && PREADY == 0)
      |-> $stable({PADDR, PWRITE, PSEL, transfer, write_read});
endproperty
assert property (access_signals_stable)
  else $error("APB_ERROR: access_signals_stable FAILED");


// ACCESS complete when PREADY=1
property access_complete;
  @(posedge PCLK) disable iff (!PRESETn)
    (state == ACCESS && PREADY == 1) |-> (next_state == IDLE);
endproperty
assert property (access_complete)
  else $error("APB_ERROR: access_complete FAILED");


// PSLVERR valid only when PREADY=1
property pslverr_valid_on_pready;
  @(posedge PCLK) disable iff (!PRESETn)
    PSLVERR |-> PREADY;
endproperty
assert property (pslverr_valid_on_pready)
  else $error("APB_ERROR: pslverr_valid_on_pready FAILED");


// PSEL stay high until PREADY=1
property psel_stable;
  @(posedge PCLK) disable iff (!PRESETn)
    PSEL |-> PSEL until_with (PREADY);
endproperty
assert property (psel_stable)
  else $error("APB_ERROR: psel_stable FAILED");


// PENABLE must assert one cycle after PSEL rises
property penable_timing;
  @(posedge PCLK) disable iff (!PRESETn)
    $rose(PSEL) |-> !PENABLE ##1 PENABLE;
endproperty
assert property (penable_timing)
  else $error("APB_ERROR: penable_timing FAILED");


// PREADY only valid during ACCESS
property pready_only_in_access;
  @(posedge PCLK) disable iff (!PRESETn)
    PREADY |-> (PSEL && PENABLE);
endproperty
assert property (pready_only_in_access)
  else $error("APB_ERROR: pready_only_in_access FAILED");


// Setup -> to Access (PSEL=1,PENABLE=0 -> PENABLE=1)
property setup_to_access_2;
  @(posedge PCLK) disable iff (!PRESETn)
    (PSEL && !PENABLE) |=> PENABLE;
endproperty
assert property (setup_to_access_2)
  else $error("APB_ERROR: setup_to_access_2 FAILED");


endinterface
   
  
