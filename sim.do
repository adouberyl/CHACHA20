# =============================================================
#  ChaCha20 - ModelSim / QuestaSim automation script
#  Run from the CHACHA20/ directory:
#      vsim -do sim.do        (GUI)
#      vsim -c -do sim.do     (batch)
# =============================================================

# ---- Unit to simulate (edit these two lines to test another block)
set TB_FILE "SRC/BENCH/chacha20_top_tb.sv"
set TB_TOP  "LIB_BENCH.chacha20_top_tb"

# ---- Clean previous simulation and libraries ----------------
catch {quit -sim}
catch {vdel -lib LIB/LIB_RTL   -all}
catch {vdel -lib LIB/LIB_BENCH -all}

# ---- Create and map libraries -------------------------------
vlib LIB/LIB_RTL
vmap LIB_RTL LIB/LIB_RTL
vlib LIB/LIB_BENCH
vmap LIB_BENCH LIB/LIB_BENCH

# ---- Compile RTL (package first, then bottom-up) ------------
set RTL_FILES [list \
    SRC/RTL/chacha_pck.sv       \
    SRC/RTL/ARX.sv              \
    SRC/RTL/quartround.sv       \
    SRC/RTL/round_colonne.sv    \
    SRC/RTL/round_diagonale.sv  \
    SRC/RTL/mux_init.sv         \
    SRC/RTL/matrix_rotation.sv  \
    SRC/RTL/reg_state.sv        \
    SRC/RTL/chacha_bloc.sv      \
    SRC/RTL/reg_512.sv          \
    SRC/RTL/compteur_init.sv    \
    SRC/RTL/fsm.sv              \
    SRC/RTL/chacha20_top.sv     \
]

foreach f $RTL_FILES {
    echo "Compiling $f"
    vlog -sv +acc -svinputport=net -work LIB_RTL $f
}

# ---- Compile testbench --------------------------------------
echo "Compiling $TB_FILE"
vlog -sv +acc -svinputport=net -L LIB_RTL -work LIB_BENCH $TB_FILE

# ---- Elaborate ----------------------------------------------
vsim -voptargs=+acc -L LIB_RTL $TB_TOP

# ---- Waveforms ----------------------------------------------
add wave -divider "Testbench"
add wave -radix hexadecimal sim:/*/*
add wave -divider "DUT internals"
add wave -radix hexadecimal sim:/*/*/*

# ---- Run -----------------------------------------------------
run -all
catch {wave zoomfull}
