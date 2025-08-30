class generator extends ncsu_component#(.T(ncsu_transaction));

  wb_transaction transaction_wb;
  i2c_transaction transaction_i2c;
  wb_agent agent_wb;
  i2c_agent agent_i2c;
  bit [7:0] temp;
  int wr = 64;
  int r= 63;
  int w;

  function new(string name = "", ncsu_component_base  parent = null);
    super.new(name,parent);
    /*if ( !$value$plusargs("GEN_TRANS_TYPE=%s", trans_name)) begin
      $display("FATAL: +GEN_TRANS_TYPE plusarg not found on command line");
      $fatal;
    end
    $display("%m found +GEN_TRANS_TYPE=%s", trans_name);*/
  endfunction

  virtual task run();
    begin
    // 32 Writes
      fork
        begin
          $cast(transaction_wb,ncsu_object_factory::create("wb_transaction"));
          //assert (transaction[i].randomize());

          transaction_wb.we=1;
          transaction_wb.addr=2'b0;
          transaction_wb.data=8'b11xxxxxx;
          agent_wb.bl_put(transaction_wb);
         
          transaction_wb.we=1;
          transaction_wb.addr=2'b1;
          transaction_wb.data=8'b0;
          agent_wb.bl_put(transaction_wb);
       
          transaction_wb.we=1;
          transaction_wb.addr=2'b10;
       
          transaction_wb.data=8'bxxxxx110;
          agent_wb.bl_put(transaction_wb);
 
          transaction_wb.we=1;
          transaction_wb.addr=2'b10;
          transaction_wb.data=8'bxxxxx100;
          agent_wb.bl_put(transaction_wb);
     
          transaction_wb.we=1;
          transaction_wb.addr=2'd1;
          transaction_wb.data=8'h44;
          agent_wb.bl_put(transaction_wb);

          transaction_wb.we=1;
          transaction_wb.addr=2'd2;
          transaction_wb.data=8'bxxxxx001;
          agent_wb.bl_put(transaction_wb);
         
          for(w=0; w<32; w++)
            begin
              transaction_wb.we=1;
              transaction_wb.addr=2'b01;
              transaction_wb.data=w;
              agent_wb.bl_put(transaction_wb);

              transaction_wb.we=1;
              transaction_wb.addr=2'b10;
              transaction_wb.data=8'bxxxxx001;
              agent_wb.bl_put(transaction_wb);
            end
          transaction_wb.we=1;
          transaction_wb.addr=2'b10;
          transaction_wb.data=8'bxxxxx101;
          agent_wb.bl_put(transaction_wb);
        end
        begin
          $cast(transaction_i2c,ncsu_object_factory::create("i2c_transaction"));
          agent_i2c.bl_put(transaction_i2c);
        end
      join_any

// 32 Reads
      fork
        begin
          transaction_wb.we=1;
          transaction_wb.addr=2'b10;
          transaction_wb.data=8'bxxxxx100;
          agent_wb.bl_put(transaction_wb);


          transaction_wb.we=1;
          transaction_wb.addr=2'b01;
          transaction_wb.data=8'h45;
          agent_wb.bl_put(transaction_wb);

          transaction_wb.we=1;
          transaction_wb.addr=2'b10;
          transaction_wb.data=8'bxxxxx001;
          agent_wb.bl_put(transaction_wb);

          repeat(32)
            begin
              transaction_wb.we=1;
              transaction_wb.addr=2'b10;
              transaction_wb.data=8'bxxxxx011;
              agent_wb.bl_put(transaction_wb);


              transaction_wb.we=0;
              transaction_wb.addr=2'b01;
              agent_wb.read_func();

            end

          transaction_wb.we=1;
          transaction_wb.addr=2'b10;
          transaction_wb.data=8'bxxxxx101;
          agent_wb.bl_put(transaction_wb);
        end
        begin
          for(integer i=0; i<32; i++)
            begin
              temp=i+100;
              transaction_i2c.read_data.push_front(temp);
            end
          agent_i2c.bl_put(transaction_i2c);
        end
      join

// 32 Writes & 32 reads
      fork
        begin

          repeat(64)
            begin
              transaction_i2c.read_data.delete();
              transaction_i2c.read_data.push_front(r);

              transaction_wb.we=1;
              transaction_wb.addr=2'b10;
              transaction_wb.data=8'bxxxxx100;
              agent_wb.bl_put(transaction_wb);

              transaction_wb.we=1;
              transaction_wb.addr=2'b01;
              transaction_wb.data=8'h44;
              agent_wb.bl_put(transaction_wb);

              transaction_wb.we=1;
              transaction_wb.addr=2'b10;
              transaction_wb.data=8'bxxxxx001;
              agent_wb.bl_put(transaction_wb);

              transaction_wb.we=1;
              transaction_wb.addr=2'b01;
              transaction_wb.data=wr;
              agent_wb.bl_put(transaction_wb);

              transaction_wb.we=1;
              transaction_wb.addr=2'b10;
              transaction_wb.data=8'bxxxxx001;
              agent_wb.bl_put(transaction_wb);


              transaction_wb.we=1;
              transaction_wb.addr=2'b10;
              transaction_wb.data=8'bxxxxx100;
              agent_wb.bl_put(transaction_wb);

              transaction_wb.we=1;
              transaction_wb.addr=2'b01;
              transaction_wb.data=8'h45;
              agent_wb.bl_put(transaction_wb);

              transaction_wb.we=1;
              transaction_wb.addr=2'b10;
              transaction_wb.data=8'bxxxxx001;
              agent_wb.bl_put(transaction_wb);

              transaction_wb.we=1;
              transaction_wb.addr=2'b10;
              transaction_wb.data=8'bxxxxx011;
              agent_wb.bl_put(transaction_wb);

              transaction_wb.we=0;
              transaction_wb.addr=2'b01;
              agent_wb.read_func();


              wr=wr+1;
              r=r-1;

            end


          transaction_wb.we=1;
          transaction_wb.addr=2'b10;
          transaction_wb.data=8'bxxxxx101;
          agent_wb.bl_put(transaction_wb);


        end


        begin

          repeat(128)
            begin
              agent_i2c.bl_put(transaction_i2c);
            end
        end
      join


    end
  endtask

  function void set_agent_wb(wb_agent agent_wb);
    this.agent_wb = agent_wb;
  endfunction

  function void set_agent_i2c(i2c_agent agent_i2c);
    this.agent_i2c = agent_i2c;
  endfunction

endclass


