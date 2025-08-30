`include "../../../verification_ip/interface_packages/i2c_pkg/i2c_pkg.sv"
`include "../../../verification_ip/environment_packages/i2cmb_env_pkg/i2cmb_env_pkg.sv"

`timescale 1ns / 10ps
module top();

  import ncsu_pkg::*;
	import wb_pkg::*;
	import i2c_pkg::*;
  import i2cmb_env_pkg::*;
	
	
	

  parameter int WB_ADDR_WIDTH = 2;
  parameter int WB_DATA_WIDTH = 8;
  parameter int NUM_I2C_BUSSES = 1;

  parameter int i2c_ADDR_WIDTH = 7;
  parameter int i2c_DATA_WIDTH = 8;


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
  logic [WB_ADDR_WIDTH-1:0] adr_monitor;
  logic  [WB_DATA_WIDTH-1:0] dat_wr_o_monitor;
  logic we_monitor;
  logic  [WB_DATA_WIDTH-1:0] data_rd;
	
	logic  [WB_DATA_WIDTH-1:0] data_rd_csr;
  logic  [WB_DATA_WIDTH-1:0] data_rd_dpr;
	logic  [WB_DATA_WIDTH-1:0] data_rd_cmdr;
	logic  [WB_DATA_WIDTH-1:0] data_rd_fsmr;


  wire sda_o;
  wire sda_i;


  bit [i2c_DATA_WIDTH-1:0] write_data [$];

  bit [1:0] start_stop=2'b11;
  bit op;

  bit [i2c_DATA_WIDTH-1:0] read_data [$];
  bit transfer_complete;
  bit [i2c_DATA_WIDTH-1:0] temp;

  bit [i2c_ADDR_WIDTH-1:0] monitor_addr;
  bit monitor_op;
  bit [i2c_DATA_WIDTH-1:0] monitor_data [$];
  bit [7:0] w;
  bit [7:0] r=63;
  bit [7:0] wr=64;

  initial
begin
      forever #5 clk=~clk; 
    end

 initial
   begin
	 /* wb_bus.master_read(.addr(2'b0), .data(data_rd_csr));
	     wb_bus.master_read(.addr(2'b1), .data(data_rd_dpr));
	     wb_bus.master_read(.addr(2'b10), .data(data_rd_cmdr));
	     wb_bus.master_read(.addr(2'b11), .data(data_rd_fsmr));
	    assert_default_register_value: assert(1);*/
    if (rst == 1) assert_default_register_value: assert (1);
     #113 rst=0;
	
   end

   i2cmb_test tst;
	 
	 
  // ****************************************************************************	 
	 
   // Instantiate the Wishbone master Bus Functional Model
   wb_if       #(
     .ADDR_WIDTH(WB_ADDR_WIDTH),
     .DATA_WIDTH(WB_DATA_WIDTH)
   )
   wb_bus (
     // System sigals
     .clk_i(clk),
     .rst_i(rst),
     // Master signals
     .cyc_o(cyc),
     .stb_o(stb),
     .ack_i(ack),
     .adr_o(adr),
     .we_o(we),
     // Slave signals
     .cyc_i(),
     .stb_i(),
     .ack_o(),
     .adr_i(),
     .we_i(),
     // Shred signals
     .dat_o(dat_wr_o),
     .dat_i(dat_rd_i)
   );

   // ****************************************************************************
   i2c_if       #(
     .i2c_ADDR_WIDTH(i2c_ADDR_WIDTH),
     .i2c_DATA_WIDTH(i2c_DATA_WIDTH),
     .i2c_num_buses(NUM_I2C_BUSSES)
   )
   i2c_bus (
     .scl_i_i2c(scl),        
     .sda_i_i2c(sda_o),         
     .scl_o_i2c(),        
     .sda_o_i2c(sda_i)
   );



  initial begin : test_flow
	  ncsu_config_db#(virtual i2c_if)::set("tst.env.agent_i2c", i2c_bus);
    ncsu_config_db#(virtual wb_if)::set("tst.env.agent_wb", wb_bus);
    tst = new("tst",null);
    wait ( rst == 0);
    tst.run();
    #100ns $finish();
  end

   // ****************************************************************************

   // Instantiate the DUT - I2C Multi-Bus Controller
   \work.iicmb_m_wb(str) #(.g_bus_num(NUM_I2C_BUSSES)) DUT
   (
     // ------------------------------------
     // -- Wishbone signals:
     .clk_i(clk),         // in    std_logic;                            -- Clock
     .rst_i(rst),         // in    std_logic;                            -- Synchronous reset (active high)
     // -------------
     .cyc_i(cyc),         // in    std_logic;                            -- Valid bus cycle indication
     .stb_i(stb),         // in    std_logic;                            -- Slave selection
     .ack_o(ack),         //   out std_logic;                            -- Acknowledge output
     .adr_i(adr),         // in    std_logic_vector(1 downto 0);         -- Low bits of Wishbone address
     .we_i(we),           // in    std_logic;                            -- Write enable
     .dat_i(dat_wr_o),    // in    std_logic_vector(7 downto 0);         -- Data input
     .dat_o(dat_rd_i),    //   out std_logic_vector(7 downto 0);         -- Data output
     // ------------------------------------
     // ------------------------------------
     // -- Interrupt request:
     .irq(irq),           //   out std_logic;                            -- Interrupt request
     // ------------------------------------
     // ------------------------------------
     // -- I2C interfaces:
     .scl_i(scl),         // in    std_logic_vector(0 to g_bus_num - 1); -- I2C Clock inputs
     .sda_i(sda_i),         // in    std_logic_vector(0 to g_bus_num - 1); -- I2C Data inputs
     .scl_o(scl),         //   out std_logic_vector(0 to g_bus_num - 1); -- I2C Clock outputs
     .sda_o(sda_o)          //   out std_logic_vector(0 to g_bus_num - 1)  -- I2C Data outputs
     // ------------------------------------
   );
	 
	 

endmodule









