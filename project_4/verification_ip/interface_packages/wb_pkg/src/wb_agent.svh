class wb_agent extends ncsu_component#(.T(wb_transaction));

  wb_configuration configuration_wb;
  wb_driver        driver_wb;
  wb_monitor       monitor_wb;
  //wb_coverage      coverage_wb;
  ncsu_component #(T) subscribers[$];
  virtual wb_if    bus_wb;

  function new(string name = "", ncsu_component_base  parent = null);
    super.new(name,parent);
    if ( !(ncsu_config_db#(virtual wb_if)::get(get_full_name(), this.bus_wb))) begin;
      $display("wb_agent::ncsu_config_db::get() call for BFM handle failed for name: %s ",get_full_name());
      $finish;
    end
  endfunction

  function void set_configuration(wb_configuration cfg_wb);
    configuration_wb = cfg_wb;
  endfunction

  virtual function void build();
    driver_wb = new("driver",this);
    driver_wb.set_configuration(configuration_wb);
    driver_wb.build();
    driver_wb.bus_wb = this.bus_wb;
    /*if ( configuration_wb.collect_coverage) begin
      coverage = new("coverage",this);
      coverage.set_configuration(configuration_wb);
      coverage.build();
      connect_subscriber(coverage_wb);
    end*/
    monitor_wb = new("monitor",this);
    monitor_wb.set_configuration(configuration_wb);
    monitor_wb.set_agent(this);
    monitor_wb.enable_transaction_viewing = 0;
    monitor_wb.build();
    monitor_wb.bus_wb = this.bus_wb;
  endfunction

  virtual function void nb_put(T trans);
    foreach (subscribers[i]) subscribers[i].nb_put(trans);
  endfunction

  virtual task bl_put(T trans);
    driver_wb.bl_put(trans);
  endtask

  virtual task read_func();
    driver_wb.read_func();
  endtask


  virtual function void connect_subscriber(ncsu_component#(T) subscriber);
    subscribers.push_back(subscriber);
  endfunction

  virtual task run();
    fork monitor_wb.run(); join_none
  endtask


endclass




