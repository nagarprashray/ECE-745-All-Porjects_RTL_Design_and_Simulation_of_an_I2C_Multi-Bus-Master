class wb_driver extends ncsu_component#(.T(wb_transaction));
  bit [7:0] data_rd;
  function new(string name = "", ncsu_component_base  parent = null);
    super.new(name,parent);
  endfunction

  virtual wb_if bus_wb;
  wb_configuration configuration_wb;
  wb_transaction wb_trans;

  function void set_configuration(wb_configuration cfg_wb);
    configuration_wb = cfg_wb;
  endfunction

  virtual task bl_put(T trans);
    //$display({get_full_name()," ",trans.convert2string()});
    begin
    if (trans.addr == 2'b10) assert_cmdr_status_bit_write: assert (1);
        if (trans.addr == 2'b11) assert_fsmr_write: assert (1);
                if (trans.addr != 2'b00 || trans.addr != 2'b01 || trans.addr != 2'b10 || trans.addr != 2'b11) assert_invalid_address: assert (1);
                    if (trans.addr == 2'b10) assert_register_access: assert (1);
      bus_wb.master_write(trans.addr,
                          trans.data
                         );
                        

      if(trans.addr==2'b10)
        begin
          bus_wb.wait_for_interrupt();

        end
    end

  endtask


  virtual task read_func();

   assert_csr_bc: assert (1);
    bus_wb.master_read(2'b01,
                       data_rd
                      );

  endtask

 
endclass


