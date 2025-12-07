class apb_master_sequence extends uvm_sequence#(apb_master_seq_item);
  `uvm_object_utils(apb_master_sequence)
  
  function new(string name = "apb_master_sequence");
  super.new(name);
  endfunction
  
  task body();
    repeat(`no_of_transaction) begin
    req = apb_master_seq_item::type_id::create("req");
    wait_for_grant();
    req.randomize();
    send_request(req);
    wait_for_item_done();
    end
  endtask
  
endclass

//write sequence
class apb_master_sequence_write extends apb_master_sequence;
  `uvm_object_utils(apb_master_sequence_write)

  function new(string name = "apb_master_sequence_write");
    super.new(name);
  endfunction

  task body();
    repeat(`no_of_transaction) begin
      req = apb_master_seq_item::type_id::create("req");
      wait_for_grant();

      req.randomize() with {
        req.write_read == 0;        
        req.transfer == 1;         // single transfer
      };

      send_request(req);
      wait_for_item_done();
    end
  endtask
endclass

//read_sequence
class apb_master_sequence_read extends apb_master_sequence;
  `uvm_object_utils(apb_master_sequence_read)

  function new(string name = "apb_master_sequence_read");
    super.new(name);
  endfunction

  task body();
    repeat(`no_of_transaction) begin
     req = apb_master_seq_item::type_id::create("req");
      wait_for_grant();

        req.randomize() with {
        req.write_read == 1;       
        req.transfer == 1;
      };

      send_request(req);
      wait_for_item_done();
    end
  endtask
endclass

//write_read
class apb_master_sequence_write_read extends apb_master_sequence;
  `uvm_object_utils(apb_master_sequence_write_read)

  bit OP; 
  bit [`ADDR_WIDTH-1:0] addr;
  int count; 
 

  function new(string name = "apb_master_sequence_write_read");
    super.new(name);
  endfunction

  task body();
   
    repeat(`no_of_transaction) begin
      req = apb_master_seq_item::type_id::create("req");
      wait_for_grant();

      req.randomize() with {
        req.write_read == OP;
        req.transfer   == 1;
      };

      send_request(req);
      wait_for_item_done();

      OP = ~OP;    
      count++;

      if(count == 2) begin
        count = 0;
        addr++;
      end
    end
  endtask
endclass



class apb_master_sequence_toggle_transfer extends apb_master_sequence;
  `uvm_object_utils(apb_master_sequence_toggle_transfer)

  bit trans_toggle;
  bit wr; 

  function new(string name = "apb_master_sequence_toggle_transfer");
    super.new(name);
  endfunction

  task body();
    repeat(`no_of_transaction) begin
      req = apb_master_seq_item::type_id::create("req");
      wait_for_grant();
      
      req.randomize() with {
        req.write_read == wr;
        req.transfer   == trans_toggle;
      };

      send_request(req);
      wait_for_item_done();

   
      trans_toggle = ~trans_toggle;
      wr = ~wr;
    end
  endtask
endclass



class apb_master_sequence_error_pslverr extends apb_master_sequence;
  `uvm_object_utils(apb_master_sequence_error_pslverr)

  function new(string name = "apb_master_sequence_error_pslverr");
    super.new(name);
  endfunction

  task body();
    repeat(`no_of_transaction) begin
      req = apb_master_seq_item::type_id::create("req");
      wait_for_grant();
      
      req.randomize() with {
         req.PSLVERR == 1;  
       
      };
      send_request(req);
      wait_for_item_done();
    end
  endtask
endclass



/*class apb_master_sequence_error_in_write extends apb_master_sequence;
  `uvm_object_utils(apb_master_sequence_error_in_write)

  function new(string name = "apb_master_sequence_error_in_write");
    super.new(name);
  endfunction

  task body();
    repeat(`no_of_transaction) begin
     
      req = apb_master_seq_item::type_id::create("req");
      wait_for_grant();
        req.randomize() with { 
          req.write_read == 1; 
          req.transfer == 1;
          req.addr_in  == 'x;
          req.wdata_in == 'x;};
      
      send_request(req);
      wait_for_item_done();
    end
  endtask
endclass

*/

class apb_master_sequence_pready extends apb_master_sequence;
  `uvm_object_utils(apb_master_sequence_pready)

  function new(string name = "apb_master_sequence_pready");
    super.new(name);
  endfunction

  task body();
    repeat(`no_of_transaction) begin
      req = apb_master_seq_item::type_id::create("req");
      wait_for_grant();

      req.randomize() with {
        req.PREADY == 0; 
      };

      send_request(req);
      wait_for_item_done();
    end
  endtask
endclass

class apb_master_regression_seq extends apb_master_sequence;
  `uvm_object_utils(apb_master_regression_seq)

  apb_master_sequence_write  seq_write;
  apb_master_sequence_read seq_read;
  apb_master_sequence_write_read seq_wr_rd;
  apb_master_sequence_toggle_transfer seq_tgl;
  apb_master_sequence_error_pslverr seq_err;
  //apb_master_sequence_error_in_write seq_err_write;
  apb_master_sequence_pready seq_pready;

  function new(string name = "apb_master_regression_seq");
    super.new(name);
  endfunction

  virtual task body();
    `uvm_do(seq_write)
    `uvm_do(seq_read)
    `uvm_do(seq_wr_rd)
    `uvm_do(seq_tgl)
    `uvm_do(seq_err)
    `uvm_do(seq_pready)
  endtask
endclass
  
