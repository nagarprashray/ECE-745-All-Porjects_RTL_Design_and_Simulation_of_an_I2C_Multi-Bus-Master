`timescale 1ns / 10ps
module top();

  parameter int WB_ADDR_WIDTH = 2;
  parameter int WB_DATA_WIDTH = 8;
  parameter int NUM_I2C_BUSSES = 1;

  parameter int i2c_ADDR_WIDTH = 7;
  parameter int i2c_DATA_WIDTH = 8;

  bit clk;
  bit rst = 1'b1;
  wire cyc;
  wire stb;
  wire we;
  tri1 ack;
  wire [WB_ADDR_WIDTH-1:0] adr;
  wire [WB_DATA_WIDTH-1:0] dat_wr_o;
  wire [WB_DATA_WIDTH-1:0] dat_rd_i;
  wire irq;
  tri [NUM_I2C_BUSSES-1:0] scl;
  logic [WB_ADDR_WIDTH-1:0] adr_monitor;
  logic [WB_DATA_WIDTH-1:0] dat_wr_o_monitor;
  logic we_monitor;
  logic [WB_DATA_WIDTH-1:0] data_rd;

  wire sda_o;
  wire sda_i;

  bit [i2c_DATA_WIDTH-1:0] write_data [$];
  bit [1:0] start_stop = 2'b11;
  bit op;

  bit [i2c_DATA_WIDTH-1:0] read_data [$];
  bit transfer_complete;
  bit [i2c_DATA_WIDTH-1:0] temp;

  bit [i2c_ADDR_WIDTH-1:0] monitor_addr;
  bit monitor_op;
  bit [i2c_DATA_WIDTH-1:0] monitor_data [$];
  bit [7:0] w;
  bit [7:0] r = 63;
  bit [7:0] wr = 64;

  // Clock generator
  initial begin
    forever #5 clk = ~clk;
  end

  // Reset generator
  initial begin
    #113 rst = 0;
  end

  // Simulation flow
  initial begin
    wb_bus.master_write(.addr(2'b0), .data(8'b1xxxxxxx));
    wb_bus.master_write(.addr(2'b1), .data(8'b0));
    wb_bus.master_write(.addr(2'b10), .data(8'bxxxxx110));

    forever begin
      if (irq == 1) break;
      wb_bus.master_read(.addr(2'b10), .data(data_rd));
      if (data_rd[7] == 1) break;
    end

    wb_bus.master_write(.addr(2'b10), .data(8'bxxxxx100));

    forever begin
      if (irq == 1) break;
      wb_bus.master_read(.addr(2'b10), .data(data_rd));
      if (data_rd[7] == 1) break;
    end

    wb_bus.master_write(.addr(2'd1), .data(8'h44));
    wb_bus.master_write(.addr(2'd2), .data(8'bxxxxx001));

    forever begin
      if (irq == 1) break;
      wb_bus.master_read(.addr(2'b10), .data(data_rd));
      if (data_rd[7] == 1) break;
    end

    for (w = 0; w < 32; w++) begin
      wb_bus.master_write(.addr(2'b01), .data(w));
      wb_bus.master_write(.addr(2'b10), .data(8'bxxxxx001));
      forever begin
        if (irq == 1) break;
        wb_bus.master_read(.addr(2'b10), .data(data_rd));
        if (data_rd[7] == 1) break;
      end
    end

    wb_bus.master_write(.addr(2'b10), .data(8'bxxxxx101));
    forever begin
      if (irq == 1) break;
      wb_bus.master_read(.addr(2'b10), .data(data_rd));
      if (data_rd[7] == 1) break;
    end

    #200000;

    wb_bus.master_write(.addr(2'b10), .data(8'bxxxxx100));
    forever begin
      if (irq == 1) break;
      wb_bus.master_read(.addr(2'b10), .data(data_rd));
      if (data_rd[7] == 1) break;
    end

    wb_bus.master_write(.addr(2'b01), .data(8'h45));
    wb_bus.master_write(.addr(2'b10), .data(8'bxxxxx001));
    forever begin
      if (irq == 1) break;
      wb_bus.master_read(.addr(2'b10), .data(data_rd));
      if (data_rd[7] == 1) break;
    end

    #200000;
    repeat (32) begin
      wb_bus.master_write(.addr(2'd2), .data(8'bxxxxx011));
      forever begin
        wb_bus.master_read(.addr(2'b10), .data(data_rd));
        if (data_rd[7] == 1) break;
      end
      wb_bus.master_read(.addr(2'b1), .data(data_rd));
    end

    wb_bus.master_write(.addr(2'b10), .data(8'bxxxxx101));
    forever begin
      if (irq == 1) break;
      wb_bus.master_read(.addr(2'b10), .data(data_rd));
      if (data_rd[7] == 1) break;
    end

    read_data.delete();

    repeat (64) begin
      read_data.push_front(r);

      wb_bus.master_write(.addr(2'b10), .data(8'bxxxxx100));
      forever begin
        if (irq == 1) break;
        wb_bus.master_read(.addr(2'b10), .data(data_rd));
        if (data_rd[7] == 1) break;
      end

      wb_bus.master_write(.addr(2'd1), .data(8'h44));
      wb_bus.master_write(.addr(2'd2), .data(8'bxxxxx001));
      forever begin
        if (irq == 1) break;
        wb_bus.master_read(.addr(2'b10), .data(data_rd));
        if (data_rd[7] == 1) break;
      end

      wb_bus.master_write(.addr(2'b01), .data(wr));
      wb_bus.master_write(.addr(2'b10), .data(8'bxxxxx001));
      forever begin
        if (irq == 1) break;
        wb_bus.master_read(.addr(2'b10), .data(data_rd));
        if (data_rd[7] == 1) break;
      end

      wb_bus.master_write(.addr(2'b10), .data(8'bxxxxx100));
      forever begin
        if (irq == 1) break;
        wb_bus.master_read(.addr(2'b10), .data(data_rd));
        if (data_rd[7] == 1) break;
      end

      wb_bus.master_write(.addr(2'b01), .data(8'h45));
      wb_bus.master_write(.addr(2'b10), .data(8'bxxxxx001));
      forever begin
        if (irq == 1) break;
        wb_bus.master_read(.addr(2'b10), .data(data_rd));
        if (data_rd[7] == 1) break;
      end

      wb_bus.master_write(.addr(2'd2), .data(8'bxxxxx011));
      forever begin
        wb_bus.master_read(.addr(2'b10), .data(data_rd));
        if (data_rd[7] == 1) break;
      end
      #200000;
      wb_bus.master_read(.addr(2'b1), .data(data_rd));

      r = r - 1;
      wr = wr + 1;
      read_data.delete();
    end

    wb_bus.master_write(.addr(2'b10), .data(8'bxxxxx101));
    forever begin
      if (irq == 1) break;
      wb_bus.master_read(.addr(2'b10), .data(data_rd));
      if (data_rd[7] == 1) break;
    end

    $display("**********************************End of Execution******************************************");
    $finish;
  end

  initial begin
    integer i;
    for (i = 0; i < 32; i++) begin
      temp = i + 100;
      read_data.push_front(temp);
    end

    forever begin
      i2c_bus.detect_start_condition(start_stop);
    end
  end

  initial begin
    forever begin
      i2c_bus.monitor(.addr(monitor_addr), .op(monitor_op), .data(monitor_data));
    end
  end

  initial begin
    forever begin
      i2c_bus.wait_for_i2c_transfer(.op(op), .write_data(write_data));
      if (op == 1) begin
        i2c_bus.provide_read_data(.read_data(read_data), .transfer_complete(transfer_complete));
      end
    end
  end

  // Wishbone master Bus Functional Model
  wb_if #(
    .ADDR_WIDTH(WB_ADDR_WIDTH),
    .DATA_WIDTH(WB_DATA_WIDTH)
  ) wb_bus (
    .clk_i(clk),
    .rst_i(rst),
    .cyc_o(cyc),
    .stb_o(stb),
    .ack_i(ack),
    .adr_o(adr),
    .we_o(we),
    .dat_o(dat_wr_o),
    .dat_i(dat_rd_i)
  );

  // I2C interface
  i2c_if #(
    .i2c_ADDR_WIDTH(i2c_ADDR_WIDTH),
    .i2c_DATA_WIDTH(i2c_DATA_WIDTH),
    .i2c_num_buses(NUM_I2C_BUSSES)
  ) i2c_bus (
    .scl_i_i2c(scl),
    .sda_i_i2c(sda_o),
    .scl_o_i2c(),
    .sda_o_i2c(sda_i)
  );

  // I2C Multi-Bus Controller
  \work.iicmb_m_wb(str) #(.g_bus_num(NUM_I2C_BUSSES)) DUT (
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
    .sda_i(sda_i),
    .scl_o(scl),
    .sda_o(sda_o)
  );

endmodule