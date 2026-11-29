# Tiny Tapeout Async FIFO project Makefile
# RTL simulation and gate-level simulation configuration
# See https://docs.cocotb.org/en/stable/quickstart.html

# Defaults
SIM ?= icarus
FST ?= -fst
TOPLEVEL_LANG ?= verilog
SRC_DIR = $(PWD)/../src

# All RTL source files required by the asynchronous FIFO design
PROJECT_SOURCES = project.v async_fifo.v fifo_mem.v gray_counter.v sync_gray.v

ifneq ($(GATES),yes)

# RTL simulation
SIM_BUILD = sim_build/rtl
VERILOG_SOURCES += $(addprefix $(SRC_DIR)/,$(PROJECT_SOURCES))

else

# Gate-level simulation
SIM_BUILD = sim_build/gl
COMPILE_ARGS += -DGL_TEST
COMPILE_ARGS += -DFUNCTIONAL
COMPILE_ARGS += -DUSE_POWER_PINS
COMPILE_ARGS += -DSIM
COMPILE_ARGS += -DUNIT_DELAY=\#1

VERILOG_SOURCES += $(PDK_ROOT)/gf180mcuD/libs.ref/gf180mcu_fd_sc_mcu7t5v0/verilog/primitives.v
VERILOG_SOURCES += $(PDK_ROOT)/gf180mcuD/libs.ref/gf180mcu_fd_sc_mcu7t5v0/verilog/gf180mcu_fd_sc_mcu7t5v0.v

# gate_level_netlist.v is generated/copied by the Tiny Tapeout GDS workflow
VERILOG_SOURCES += $(PWD)/gate_level_netlist.v

endif

# Share configuration/include files between RTL and testbench
COMPILE_ARGS += -I$(SRC_DIR)

# Testbench and cocotb module
VERILOG_SOURCES += $(PWD)/tb.v
TOPLEVEL = tb
COCOTB_TEST_MODULES = test

# Cocotb simulator make rules
include $(shell cocotb-config --makefiles)/Makefile.sim
