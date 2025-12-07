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

endinterface
   
  
