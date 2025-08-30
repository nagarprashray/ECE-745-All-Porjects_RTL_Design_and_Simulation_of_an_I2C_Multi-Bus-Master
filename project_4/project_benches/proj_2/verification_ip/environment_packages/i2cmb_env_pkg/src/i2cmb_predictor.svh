class predictor extends ncsu_component#(.T(wb_transaction));

  ncsu_component#(i2c_transaction) scoreboard;
  i2c_transaction transport_trans;
  i2c_transaction i2c_pred_transaction;
  env_configuration configuration;

  bit [7:0] data_temp [$];
  bit start_condition;
  bit stop_condition;
  bit [7:0] addr_op_temp;

  function new(string name = "", ncsu_component_base  parent = null);
    super.new(name,parent);
    $cast(transport_trans,ncsu_object_factory::create("i2c_transaction"));
    $cast(i2c_pred_transaction,ncsu_object_factory::create("i2c_transaction"));
  endfunction

  function void set_configuration(env_configuration cfg);
    configuration = cfg;
  endfunction

  virtual function void set_scoreboard(ncsu_component #(i2c_transaction) scoreboard);
    this.scoreboard = scoreboard;
  endfunction

  virtual function void nb_put(T trans);
    //$display({get_full_name()," ",trans.convert2string()});
    if( trans.addr == 2'd2 && trans.data[2:0] == 3'b110)
      begin
        data_temp.delete();
      end
    start_condition = 0;
    stop_condition = 0;

    if(trans.addr == 2'd2 && trans.data [2:0] == 3'b100)
      begin
        start_condition=1;
      end

    if(trans.addr == 2'd2 && trans.data[2:0] == 3'b101)
      begin
        stop_condition=1;
      end

    if(trans.addr == 2'd1)
      begin
        data_temp.push_front(trans.data);
      end

    if(data_temp.size() !=0 && (start_condition || stop_condition ))
      begin
        addr_op_temp = data_temp[data_temp.size()-1];
        i2c_pred_transaction.addr = addr_op_temp [7:1];
        i2c_pred_transaction.op = addr_op_temp[0] ;
        data_temp.delete(data_temp.size()-1);
        i2c_pred_transaction.data = data_temp;

        scoreboard.nb_transport(i2c_pred_transaction, transport_trans);

        start_condition=0;
        stop_condition=0;
        data_temp.delete();

      end
  endfunction

endclass


