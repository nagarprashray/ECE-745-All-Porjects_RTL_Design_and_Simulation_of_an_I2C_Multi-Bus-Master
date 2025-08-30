export ECE745_PROJECT_HOME ?= $(PWD)/../../..
GEN_TRANS_TYPE ?= wb_transaction
test1name ?= test_start_stop
test2name ?= test_single_read_data
test3name ?= test_cont_read_data
test4name ?= test_single_write_data
test5name ?= test_cont_write_data
test6name ?= test_repeated_start
test7name ?= test_single_alt_read_write
test8name ?= test_cont_alt_read_write
test9name ?= test_slave_address_mismatch


include $(ECE745_PROJECT_HOME)/verification_ip/interface_packages/wb_pkg/Makefile

include $(ECE745_PROJECT_HOME)/verification_ip/interface_packages/i2c_pkg/Makefile

include $(ECE745_PROJECT_HOME)/verification_ip/environment_packages/i2cmb_env_pkg/Makefile

include $(ECE745_PROJECT_HOME)/verification_ip/ncsu_pkg/Makefile

SEED ?= 12345

clean: 
	rm -rf work *.wlf transcript
	
clean_ucdb:
	rm -f *.ucdb

clean_coverage:
	rm -rf covhtmlreport
	
	
comp_I2C_MB:
	vcom -cover sbcefx ../rtl/iicmb_int_pkg.vhd
	vcom -cover sbcefx ../rtl/iicmb_pkg.vhd
	vcom -cover sbcefx ../rtl/mbyte.vhd
	vcom -cover sbcefx ../rtl/mbit.vhd
	vcom -cover sbcefx ../rtl/bus_state.vhd
	vcom -cover sbcefx ../rtl/filter.vhd
	vcom -cover sbcefx ../rtl/conditioner.vhd
	vcom -cover sbcefx ../rtl/conditioner_mux.vhd
	vcom -cover sbcefx ../rtl/iicmb_m.vhd
	vcom -cover sbcefx ../rtl/regblock.vhd
	vcom -cover sbcefx ../rtl/wishbone.vhd
	vcom -cover sbcefx ../rtl/iicmb_m_wb.vhd

comp_bench: comp_wb_pkg
	vlog -cover sbcefx ../testbench/top.sv

optimize:
		vopt +cover=bcefsx +acc top -o optimized_debug_top_tb

compile: comp_I2C_MB comp_bench comp_i2c_pkg comp_i2cmb_env_pkg comp_ncsu_pkg optimize

simulate:
	vsim  -coverage -sv_seed $(SEED) -i -classdebug -msgmode both -do "set NoQuitOnFinish 1; do wave.do;run -a;do coverage_merge_and_report.do;" +GEN_TRANS_TYPE=$(GEN_TRANS_TYPE) optimized_debug_top_tb

#debug: clean compile simulate

run_cli:
	vsim -coverage -c -sv_seed $(SEED) -do "set NoQuitOnFinish 1; run -all; coverage attribute -name TESTNAME -value $(test1name); coverage save $(test1name).$(SEED).ucdb; quit -f" +GEN_TRANS_TYPE=$(test1name)  +GEN_SEQ_TYPE=$(GEN_SEQ_TYPE_DIR) optimized_debug_top_tb
	vsim -coverage -c -sv_seed $(SEED) -do "set NoQuitOnFinish 1; run -all; coverage attribute -name TESTNAME -value $(test2name); coverage save $(test2name).$(SEED).ucdb; quit -f" +GEN_TRANS_TYPE=$(test2name)  +GEN_SEQ_TYPE=$(GEN_SEQ_TYPE_DIR) optimized_debug_top_tb
	vsim -coverage -c -sv_seed $(SEED) -do "set NoQuitOnFinish 1; run -all; coverage attribute -name TESTNAME -value $(test3name); coverage save $(test3name).$(SEED).ucdb; quit -f" +GEN_TRANS_TYPE=$(test3name)  +GEN_SEQ_TYPE=$(GEN_SEQ_TYPE_DIR) optimized_debug_top_tb
	vsim -coverage -c -sv_seed $(SEED) -do "set NoQuitOnFinish 1; run -all; coverage attribute -name TESTNAME -value $(test4name); coverage save $(test4name).$(SEED).ucdb; quit -f" +GEN_TRANS_TYPE=$(test4name)  +GEN_SEQ_TYPE=$(GEN_SEQ_TYPE_DIR) optimized_debug_top_tb
	vsim -coverage -c -sv_seed $(SEED) -do "set NoQuitOnFinish 1; run -all; coverage attribute -name TESTNAME -value $(test5name); coverage save $(test5name).$(SEED).ucdb; quit -f" +GEN_TRANS_TYPE=$(test5name)  +GEN_SEQ_TYPE=$(GEN_SEQ_TYPE_DIR) optimized_debug_top_tb
	vsim -coverage -c -sv_seed $(SEED) -do "set NoQuitOnFinish 1; run -all; coverage attribute -name TESTNAME -value $(test6name); coverage save $(test6name).$(SEED).ucdb; quit -f" +GEN_TRANS_TYPE=$(test6name)  +GEN_SEQ_TYPE=$(GEN_SEQ_TYPE_DIR) optimized_debug_top_tb
	vsim -coverage -c -sv_seed $(SEED) -do "set NoQuitOnFinish 1; run -all; coverage attribute -name TESTNAME -value $(test7name); coverage save $(test7name).$(SEED).ucdb; quit -f" +GEN_TRANS_TYPE=$(test7name)  +GEN_SEQ_TYPE=$(GEN_SEQ_TYPE_DIR) optimized_debug_top_tb
	vsim -coverage -c -sv_seed $(SEED) -do "set NoQuitOnFinish 1; run -all; coverage attribute -name TESTNAME -value $(test8name); coverage save $(test8name).$(SEED).ucdb; quit -f" +GEN_TRANS_TYPE=$(test8name)  +GEN_SEQ_TYPE=$(GEN_SEQ_TYPE_DIR) optimized_debug_top_tb
	vsim -coverage -c -sv_seed $(SEED) -do "set NoQuitOnFinish 1; run -all; coverage attribute -name TESTNAME -value $(test9name); coverage save $(test9name).$(SEED).ucdb; quit -f" +GEN_TRANS_TYPE=$(test9name)  +GEN_SEQ_TYPE=$(GEN_SEQ_TYPE_DIR) optimized_debug_top_tb
	
run_gui:
	vsim -coverage -sv_seed $(SEED) -i -classdebug -msgmode both -do "set NoQuitOnFinish 1; do wave.do;run -a; coverage open ./sim_and_testplan_merged.ucdb" +GEN_TRANS_TYPE=$(GEN_TRANS_TYPE) optimized_debug_top_tb
	
convert_testplan:
	xml2ucdb -format Excel ./i2cmb_test_plan.xml ./i2cmb_test_plan.ucdb


merge_coverage:
	vcover merge -stats=none -strip 0 -totals sim_and_testplan_merged.ucdb ./*.ucdb
	
merge_coverage_with_test_plan:
	vsim -do "do load_ucdbs_and_merge_with_test_plan.do;"



report_coverage:
	vcover report -details -html -htmldir covhtmlreport -assert -directive -cvg -code bcefst -threshL 50 -threshH 90 ./sim_and_testplan_merged.ucdb

cli: clean compile run_cli
debug: clean_ucdb clean_coverage convert_testplan cli merge_coverage report_coverage run_gui
