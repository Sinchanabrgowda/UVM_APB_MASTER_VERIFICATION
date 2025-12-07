class apb_master_seq_item extends uvm_sequence_item;
  
   //master inputs from slave
  rand logic [`DATA_WIDTH - 1: 0] PRDATA;
  rand logic PREADY;
  rand logic PSLVERR;
  //master inputs from axi
  rand logic transfer;
  rand logic write_read;
  rand logic [`ADDR_WIDTH - 1: 0] addr_in;
  rand logic [`DATA_WIDTH - 1: 0] wdata_in;
  rand logic [`DATA_WIDTH/8 - 1: 0] strb_in;
  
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
  
  `uvm_object_utils_begin(apb_master_seq_item)
  //inputs
  `uvm_field_int(PRDATA, UVM_ALL_ON)
  `uvm_field_int(PREADY, UVM_ALL_ON)
  `uvm_field_int(PSLVERR, UVM_ALL_ON)
  `uvm_field_int(transfer, UVM_ALL_ON)
  `uvm_field_int(write_read, UVM_ALL_ON)
  `uvm_field_int(addr_in, UVM_ALL_ON)
  `uvm_field_int(wdata_in, UVM_ALL_ON)
  `uvm_field_int(strb_in, UVM_ALL_ON)
  //outputs
  `uvm_field_int(PADDR, UVM_ALL_ON)
  `uvm_field_int(PSEL, UVM_ALL_ON)
  `uvm_field_int(PENABLE, UVM_ALL_ON)
  `uvm_field_int(PWRITE, UVM_ALL_ON)
  `uvm_field_int(PWDATA, UVM_ALL_ON)
  `uvm_field_int(PSTRB, UVM_ALL_ON)
  `uvm_field_int(rdata_out, UVM_ALL_ON)
  `uvm_field_int(transfer_done, UVM_ALL_ON)
  `uvm_field_int(error, UVM_ALL_ON)
  
  `uvm_object_utils_end
  
  function new(string name = "apb_master_seq_item");
    super.new(name);
  endfunction
 
  

  
endclass

