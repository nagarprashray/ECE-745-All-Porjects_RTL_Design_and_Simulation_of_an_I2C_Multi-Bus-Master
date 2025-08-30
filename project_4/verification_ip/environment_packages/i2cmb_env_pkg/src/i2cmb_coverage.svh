class coverage extends ncsu_component#(.T(wb_transaction));

  env_configuration     configuration;
 // abc_transaction_base  covergae_transaction;
 // header_type_t         header_type;
  //bit                   loopback;
  //bit                   invert;
bit [3:0] illegal_transition_var;
bit [1:0] register_values_var;

  covergroup coverage_fsm_cg;
      option.per_instance = 1;
    option.name = get_full_name();
    illegal_transition: coverpoint illegal_transition_var;
   /* loopback:    coverpoint loopback;
    invert:      coverpoint invert;
    header_x_loopback: cross header_type, loopback;
    header_x_invert:   cross header_type, invert;*/
  endgroup
  
    covergroup coverage_register_cg;
      option.per_instance = 1;
    option.name = get_full_name();
    register_values: coverpoint register_values_var
    {
    bins a = { [0:3] };
    bins others [] = default;
    }
  endgroup

  function void set_configuration(env_configuration cfg);
      configuration = cfg;
  endfunction

  function new(string name = "", ncsu_component_base  parent = null);
    super.new(name,parent);
    coverage_fsm_cg = new;
        coverage_register_cg = new;
  endfunction

  virtual function void nb_put(T trans);
   /* $display({get_full_name()," ",trans.convert2string()});
    header_type = header_type_t'(trans.header[63:60]);
    loopback    = configuration.loopback;
    invert      = configuration.invert;*/
    coverage_fsm_cg.sample();
        coverage_register_cg.sample();
  endfunction

endclass

