interface i2c_if       #(
  int i2c_ADDR_WIDTH = 7,                                
  int i2c_DATA_WIDTH = 8, 
  int i2c_num_buses =1                               
)
  (
    input wire[i2c_num_buses-1:0] scl_i_i2c,        
    input wire[i2c_num_buses-1:0] sda_i_i2c,         
    output reg[i2c_num_buses-1:0] scl_o_i2c,        
    output reg[i2c_num_buses-1:0] sda_o_i2c


  );

  bit [1:0] start_stop=2'b11;
  integer slave_addr=7'b0100010;
  bit [i2c_ADDR_WIDTH-1:0] adr_reg;
  int i;
  int j;
  int k;
  bit control=1;
  bit i2c_driver=0;
  bit [i2c_DATA_WIDTH-1:0] data_reg;
  bit stop_condition;
  bit start_condition;
  bit old_value;
  bit [i2c_DATA_WIDTH-1:0] read_reg;
  bit error_flag=0;
  bit [i2c_DATA_WIDTH-1:0] monitor_data_reg;
  bit [i2c_DATA_WIDTH-1:0] monitor_read_reg;
  bit monitor_old_value;
  int size;

  int l;
  int m;
  int n;

  assign sda_o_i2c=control?sda_i_i2c:i2c_driver;

  task detect_start_condition(output bit [1:0] start_stop);
    fork
      begin
        @(negedge sda_i_i2c)
        begin
          if(scl_i_i2c) 
            begin
              stop_condition=0;
              start_condition=1;
              start_stop=2'b00;
              $display("Start Condition");
            end
        end
      end
      begin
        @(posedge sda_i_i2c)
        begin
          if(scl_i_i2c)
            begin
              start_stop=2'b01;
              stop_condition=1;
              start_condition=0;
              $display("Stop Condition");
            end
        end
      end
      begin
        @(negedge sda_i_i2c)
        begin
          if(!scl_i_i2c)
            begin
              start_condition=0;
              start_stop=2'b10;
            end
        end
      end
      begin
        @(posedge sda_i_i2c)
        begin
          if(!scl_i_i2c) 
            begin
              start_condition=0;
              start_stop=2'b10;
            end
        end
      end
    join_any
  endtask


  initial
    begin
      forever
        begin
          detect_start_condition(start_stop);
        end
    end


  task wait_for_i2c_transfer(output bit op,output bit [i2c_DATA_WIDTH-1:0] write_data [$]);
    begin 
      control=1;
      i2c_driver=1'b0;
      //$display("waiting for start condition insdie wait for i2c task");
      wait(start_condition==1); 
      //$display("Inside wait for i2c task of i2c");
      begin 
        i=6;
        begin
          repeat(7)
            begin
              @(posedge scl_i_i2c);
              begin
                control=1;

                adr_reg[i]=sda_i_i2c;
                i=i-1;
              end
            end
        end
        begin
          @(posedge scl_i_i2c);
          if(sda_i_i2c==0) 
            begin
              op=1'b0;
            end
          else
            begin
              op=1'b1;
            end
        end


        begin
          if(slave_addr==adr_reg)
            begin
              //	$display("slave address match");
            end
          begin
            @(posedge scl_i_i2c);
            control=0;
          end
        end
        if(op==0)
          begin		
            forever
              begin
                //$display("enterd forever again in wait for i2c"); 
                @(posedge scl_i_i2c)
                begin 
                  //$display("checking old value in monitor write"); 
                  control=1;
                  old_value=sda_i_i2c;
                end
                @(negedge scl_i_i2c)
                begin
                  //$display("checking break condition in wait for i2c");
                  if(stop_condition==1 || start_condition==1)
                    begin
                      stop_condition=0;
                      //$display("exiting wait for i2c task inside i2c interfcae");
                      break;
                    end
                  else 
                    begin
                      //$display("did not exit wait for i2c task inside i2c interfcae");
                      data_reg[7]=old_value;
                    end
                end
                if(op==1'b0 && slave_addr==adr_reg)
                  begin 
                    j=6;
                    repeat(7)
                      begin
                        @(posedge scl_i_i2c);
                        begin
                          data_reg[j]=sda_i_i2c;
                          j=j-1;
                        end
                      end
                    write_data.push_front(data_reg);
                    @(posedge scl_i_i2c);
                    begin
                      control=0;
                    end
                  end

              end
          end		
      end
    end
  endtask


  task provide_read_data( input bit [i2c_DATA_WIDTH-1:0] read_data [$],output bit transfer_complete);
    begin
      size=read_data.size();
      repeat(read_data.size())
        begin 
          if(stop_condition==1 || start_condition==1)
            begin 
              stop_condition=0;
              break;
            end
          read_reg=read_data.pop_back();
          k=7;
          repeat(8)
            begin
              @(negedge scl_i_i2c);
              begin
                control=0;
                i2c_driver=read_reg[k];
              end
              k=k-1;
            end
          @(negedge scl_i_i2c);
          control=1;
          @(posedge scl_i_i2c);
        end
      transfer_complete=1;
    end
  endtask


  task monitor( output bit [i2c_ADDR_WIDTH-1:0] addr, output bit
               op, output bit [i2c_DATA_WIDTH-1:0] data [$]);

    begin 
      wait(start_condition==1); 
      data.delete();
      begin 
        l=6;
        begin
          repeat(7)
            begin
              @(posedge scl_i_i2c);
              begin
                addr[l]=sda_i_i2c;
                l=l-1;
              end
            end
          // $display("Address inside monitor is %d",addr);
        end
        begin
          @(posedge scl_i_i2c);
          if(sda_i_i2c==0) 
            begin
              op=1'b0;
            end
          else
            begin
              op=1'b1;
            end
          //$display(" Value assigned to read/write bit inside monitor is %d",op);
        end

        begin
          if(slave_addr!=addr)
            begin
              $display(" Error: slave address did not match");
            end
          begin
            @(posedge scl_i_i2c);
          end
        end
        if(op==0)
          begin		
            forever
              begin 
                //	$display("enterd forever again in monitor write"); 
                @(posedge scl_i_i2c)
                begin 
                  //$display("checking old value in monitor write"); 
                  monitor_old_value=sda_i_i2c;
                end
                @(negedge scl_i_i2c)
                begin
                  //$display("checking stop condition in monitor write stop value %d",stop_condition); 
                  if(stop_condition==1 || start_condition==1)
                    begin
                      break;
                    end
                  else 
                    begin
                      monitor_data_reg[7]=old_value;
                    end
                end
                if(op==1'b0 && slave_addr==addr)
                  begin 
                    m=6;
                    repeat(7)
                      begin
                        @(posedge scl_i_i2c);
                        begin
                          monitor_data_reg[m]=sda_i_i2c;
                          m=m-1;
                        end
                      end
                    // $display("Write data inside monitor task is %d",monitor_data_reg);
                    data.push_front(monitor_data_reg);
                    @(posedge scl_i_i2c);
                    begin
                    end
                  end
              end
          end		

        else if(op==1)
          begin
            @(posedge scl_i_i2c);
            repeat(size)
              begin 
                if(stop_condition==1 || start_condition==1)
                  begin 
                    break;
                  end
                n=7;
                repeat(8)
                  begin
                    @(negedge scl_i_i2c);
                    begin
                      monitor_read_reg[n]=sda_o_i2c;
                    end
                    n=n-1;
                  end
                data.push_front( monitor_read_reg);
                //$display("Read data inside monitor task is %d", monitor_read_reg);
                @(negedge scl_i_i2c);
              end
          end
      end
    end


  endtask
endinterface
