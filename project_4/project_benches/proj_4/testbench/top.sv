`timescale 1ns / 10ps

import ncsu_pkg::*;
import i2c_pkg::*;
import wb_pkg::*;
import i2cmb_env_pkg::*;

module top();

parameter int WB_ADDR_WIDTH = 2;
parameter int WB_DATA_WIDTH = 8;
parameter int NUM_I2C_BUSSES = 1;
parameter int I2C_DATA_WIDTH = 8;
parameter int I2C_ADDR_WIDTH = 7;

bit  clk;
bit  rst = 1'b1;
wire cyc;
wire stb;
wire we;
tri1 ack;
wire [WB_ADDR_WIDTH-1:0] adr;
wire [WB_DATA_WIDTH-1:0] dat_wr_o;
wire [WB_DATA_WIDTH-1:0] dat_rd_i;
wire irq;
tri  [NUM_I2C_BUSSES-1:0] scl;
tri  [NUM_I2C_BUSSES-1:0] sda;

logic  [WB_ADDR_WIDTH-1:0] addr;
logic  [WB_DATA_WIDTH-1:0] data;
logic  we_temp;
string trans_name;

initial begin : clk_gen
  clk = 0;
  forever begin
    #10ns clk = ~clk;
  end
end

initial begin
  #113ns rst = 1'b0;
end

initial begin
  bit [I2C_ADDR_WIDTH-1:0] address;
  bit [I2C_DATA_WIDTH-1:0] data[];
  bit operation;
  forever begin
    i2c_bus.monitor(address,operation,data);
    if(data.size()) begin
      if(operation == 1'b1)
        $display("I2C Bus Read");
      else
        $display("I2C Bus Write");
      for(int i=0;i<data.size();i=i+1) 
        $display(" %d",data[i]);
    end
  end 
end

i2c_if #(
    .I2C_ADDR_WIDTH(I2C_ADDR_WIDTH),
    .I2C_DATA_WIDTH(I2C_DATA_WIDTH))
i2c_bus(
    .scl(scl),
    .sda(sda)
);

wb_if #(
      .ADDR_WIDTH(WB_ADDR_WIDTH),
      .DATA_WIDTH(WB_DATA_WIDTH)
      )
wb_bus (
  .clk_i(clk),
  .rst_i(rst),
  .irq_i(irq),
  .cyc_o(cyc),
  .stb_o(stb),
  .ack_i(ack),
  .adr_o(adr),
  .we_o(we),
  .cyc_i(),
  .stb_i(),
  .ack_o(),
  .adr_i(),
  .we_i(),
  .dat_o(dat_wr_o),
  .dat_i(dat_rd_i)
);

\work.iicmb_m_wb(str) #(.g_bus_num(NUM_I2C_BUSSES)) DUT
  (
    .clk_i(clk),
    .rst_i(rst),
    .cyc_i(cyc),
    .stb_i(stb),
    .ack_o(ack),
    .adr_i(adr),
    .we_i(we),
    .dat_i(dat_wr_o),
    .dat_o(dat_rd_i),
    .irq(irq),
    .scl_i(scl),
    .sda_i(sda),
    .scl_o(scl),
    .sda_o(sda)
  );

i2cmb_test_base tst;
i2cmb_random_test_base random_tst;

initial begin : test_flow
    $value$plusargs("TEST_NAME=%s", trans_name);
    $display(trans_name);
    if(trans_name == "i2cmb_test_base") begin
     ncsu_config_db#(virtual wb_if)::set("tst.env.p0_agent", wb_bus);
    ncsu_config_db#(virtual i2c_if)::set("tst.env.p1_agent", i2c_bus);
    tst = new("tst",null);
    wait ( rst == 0);
    tst.run();
end
    else if(trans_name == "i2cmb_random_test_base") begin
      ncsu_config_db#(virtual wb_if)::set("random_tst.env.p0_agent", wb_bus);
    ncsu_config_db#(virtual i2c_if)::set("random_tst.env.p1_agent", i2c_bus);
     random_tst = new("random_tst",null);
      wait ( rst == 0);
    random_tst.run();
    end
  end

endmodule