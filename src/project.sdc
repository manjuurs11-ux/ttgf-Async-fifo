
# ============================================================
# Asynchronous FIFO - Tiny Tapeout GF180
# Write clock : ui_in[0]
# Read clock  : ui_in[1]
# ============================================================

# Shared timing values (both clocks use CLOCK_PERIOD)
set input_delay_value  [expr $::env(CLOCK_PERIOD) * $::env(IO_DELAY_CONSTRAINT) / 100]
set output_delay_value [expr $::env(CLOCK_PERIOD) * $::env(IO_DELAY_CONSTRAINT) / 100]

# Design constraints
set_max_fanout $::env(MAX_FANOUT_CONSTRAINT) [current_design]

if { [info exists ::env(MAX_TRANSITION_CONSTRAINT)] } {
    set_max_transition $::env(MAX_TRANSITION_CONSTRAINT) [current_design]
}

if { [info exists ::env(MAX_CAPACITANCE_CONSTRAINT)] } {
    set_max_capacitance $::env(MAX_CAPACITANCE_CONSTRAINT) [current_design]
}

set cap_load [expr $::env(OUTPUT_CAP_LOAD) / 1000.0]

# ------------------------------------------------------------
# Remove write/read clocks from the regular input list
# ------------------------------------------------------------

set data_inputs [all_inputs]

foreach clk_port [list [get_ports {ui_in[0]}] [get_ports {ui_in[1]}]] {
    set idx [lsearch $data_inputs $clk_port]
    if {$idx >= 0} {
        set data_inputs [lreplace $data_inputs $idx $idx]
    }
}

# ------------------------------------------------------------
# Write clock
# ------------------------------------------------------------

create_clock \
    [get_ports {ui_in[0]}] \
    -name wr_clk \
    -period $::env(CLOCK_PERIOD)

set_input_delay \
    $input_delay_value \
    -clock [get_clocks wr_clk] \
    $data_inputs

set_output_delay \
    $output_delay_value \
    -clock [get_clocks wr_clk] \
    [all_outputs]

# ------------------------------------------------------------
# Read clock
# ------------------------------------------------------------

create_clock \
    [get_ports {ui_in[1]}] \
    -name rd_clk \
    -period $::env(CLOCK_PERIOD)

set_input_delay \
    $input_delay_value \
    -clock [get_clocks rd_clk] \
    -add_delay \
    $data_inputs

set_output_delay \
    $output_delay_value \
    -clock [get_clocks rd_clk] \
    -add_delay \
    [all_outputs]

# ------------------------------------------------------------
# Asynchronous clock domains
# ------------------------------------------------------------

set_clock_groups \
    -asynchronous \
    -group [get_clocks wr_clk] \
    -group [get_clocks rd_clk]

# ------------------------------------------------------------
# Clock uncertainty and transition
# ------------------------------------------------------------

set_clock_uncertainty \
    $::env(CLOCK_UNCERTAINTY_CONSTRAINT) \
    [all_clocks]

set_clock_transition \
    $::env(CLOCK_TRANSITION_CONSTRAINT) \
    [all_clocks]

# ------------------------------------------------------------
# Input driving cells
# ------------------------------------------------------------

set_driving_cell \
    -lib_cell [lindex [split $::env(SYNTH_DRIVING_CELL) "/"] 0] \
    -pin [lindex [split $::env(SYNTH_DRIVING_CELL) "/"] 1] \
    $data_inputs

# ------------------------------------------------------------
# Clock driving cells
# ------------------------------------------------------------

if { ![info exists ::env(SYNTH_CLK_DRIVING_CELL)] } {
    set ::env(SYNTH_CLK_DRIVING_CELL) $::env(SYNTH_DRIVING_CELL)
}

set_driving_cell \
    -lib_cell [lindex [split $::env(SYNTH_CLK_DRIVING_CELL) "/"] 0] \
    -pin [lindex [split $::env(SYNTH_CLK_DRIVING_CELL) "/"] 1] \
    [list [get_ports {ui_in[0]}] [get_ports {ui_in[1]}]]

# ------------------------------------------------------------
# Output load
# ------------------------------------------------------------

set_load $cap_load [all_outputs]

# ------------------------------------------------------------
# Timing derating
# ------------------------------------------------------------

set_timing_derate \
    -early \
    [expr 1 - $::env(TIME_DERATING_CONSTRAINT) / 100.0]

set_timing_derate \
    -late \
    [expr 1 + $::env(TIME_DERATING_CONSTRAINT) / 100.0]

# ------------------------------------------------------------
# Clock propagation
# ------------------------------------------------------------

if { [info exists ::env(OPENLANE_SDC_IDEAL_CLOCKS)] && $::env(OPENLANE_SDC_IDEAL_CLOCKS) } {
    unset_propagated_clock [all_clocks]
} else {
    set_propagated_clock [all_clocks]
}
