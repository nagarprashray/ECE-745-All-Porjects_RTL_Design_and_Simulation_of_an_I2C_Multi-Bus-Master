`include "../../ncsu_pkg/ncsu_macros.svh"
`include "../../interface_packages/i2c_pkg/i2c_pkg.sv"
package i2cmb_env_pkg;
import ncsu_pkg::*;
import i2c_pkg::*;
import wb_pkg::*;

`include "src/i2cmb_scoreboard.svh"

`include "src/i2cmb_generator.svh"
`include "src/i2cmb_env_configuration.svh"
`include "src/i2cmb_coverage.svh"
`include "src/i2cmb_predictor.svh"
`include "src/i2cmb_environment.svh"


`include "src/i2cmb_test.svh"
`include "src/test_start_stop.svh"
`include "src/test_single_read_data.svh"
`include "src/test_cont_read_data.svh"
`include "src/test_single_write_data.svh"
`include "src/test_cont_write_data.svh"
`include "src/test_repeated_start.svh"
`include "src/test_single_alt_read_write.svh"
`include "src/test_cont_alt_read_write.svh"
`include "src/test_slave_address_mismatch.svh"


endpackage