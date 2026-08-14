# ChaCha20 Stream Cipher — SystemVerilog RTL Implementation

Hardware implementation and functional verification of the **ChaCha20** stream cipher in **SystemVerilog (IEEE 1800-2012)**, simulated with **ModelSim / QuestaSim**.

The design builds a 512-bit internal state from a 256-bit key, a 96-bit nonce, a 32-bit block counter and the standard 128-bit constant, scrambles it through 20 ARX-based rounds, adds the result to the initial state to form the keystream, then XORs the keystream with the plaintext to produce the ciphertext.

Academic project — Digital Systems Design, ISMIN / Mines Saint-Étienne, 2025–2026.

---

## 1. Design overview

### Algorithm

ChaCha20 works on a 4×4 matrix of 32-bit words. Twenty rounds are applied, alternating **column rounds** and **diagonal rounds**, each round consisting of four **quarter-rounds**. A quarter-round is built from four **ARX** stages (Add, Rotate, XOR) with left-rotation amounts of 16, 12, 8 and 7 bits. The final keystream is the word-wise sum, modulo 2³², of the scrambled state and the initial state.

### Module hierarchy

| File (`SRC/RTL/`) | Module | Role |
|---|---|---|
| `chacha_pck.sv` | `chacha_pck` (package) | `state_t` (16×32-bit state), `rotation_t` (`LEFT_SHIFT` / `RIGHT_SHIFT`), FSM state enum |
| `ARX.sv` | `ARX` | Parameterised primitive: `sum_o = augend_i + addend_i`, `shift_o = (xor_i ^ sum_o) <<< nb_bits` |
| `quartround.sv` | `quarterround` | Four chained `ARX` instances (rotations 16 / 12 / 8 / 7) |
| `round_colonne.sv` | `round_colonne` | Four quarter-rounds on the columns of the state |
| `round_diagonale.sv` | `round_diagonale` | Four quarter-rounds on the diagonals of the state |
| `matrix_rotation.sv` | `matrix_rotation` | Row-wise left or right rotation of the state matrix |
| `mux_init.sv` | `mux_init` | Selects the initial state or the feedback state |
| `reg_state.sv` | `reg_state` | 16×32-bit state register (only synchronous element of the round loop) |
| `chacha_bloc.sv` | `chacha_bloc` | Keystream generator: round loop + final modular addition |
| `reg_512.sv` | `reg_512` | Converts and stores the keystream as a flat 512-bit register |
| `compteur_init.sv` | `compteur_init` | 5-bit counter: round index (0…19), then ciphertext slice index (0…2) |
| `fsm.sv` | `FSM` | Moore control FSM |
| `chacha20_top.sv` | `chacha20_top` | Top level: state build, keystream generation, 128-bit slice selection, XOR |

### Iterative round datapath

Instantiating ten column-round blocks and ten diagonal-round blocks would replicate the ARX logic twenty times. Instead, the design uses a **single `round_colonne` block inside a feedback loop**. A diagonal round is obtained by rotating the rows of the state (`LEFT_SHIFT`), applying the column round, then rotating back (`RIGHT_SHIFT`) — `matrix_rotation` turns the diagonals into columns. This trades twenty cycles of latency for a twentyfold reduction in round hardware.

Because `reg_state` is the only synchronous block in the loop, the round computed combinationally at cycle *i−1* is the one registered at cycle *i*. The FSM output encoding accounts for this one-cycle skew: the `Round_colonne` state drives `rotation_o = RIGHT_SHIFT` to prepare the *next* registered value.

### Control FSM

Moore machine, active-low asynchronous reset:

```
Idle → Init_cpt → Round_colonne ⇄ Round_diagonale → Add → Wait_slice ⇄ Xor → Xor_done → End → Idle
```

- `Idle` — all outputs low, waits for `start_i`.
- `Init_cpt` — resets the counter and enables state-register writes.
- `Round_colonne` / `Round_diagonale` — 20 alternating rounds, counter 0 → 19 (`0x13`).
- `Add` — keystream latched into `reg_512`, `end_o` asserted, counter reset.
- `Wait_slice` / `Xor` / `Xor_done` — one 128-bit ciphertext slice per counter value (0, 1, 2), gated by `data_valid_i`, `cipher_valid_o` asserted in `Xor`.
- `End` — returns to `Idle` on the next rising edge.

### Top-level interface

```systemverilog
module chacha20_top (
  input  logic         clock_i,
  input  logic         resetb_i,       // active-low asynchronous reset
  input  logic         start_i,        // starts keystream generation
  input  logic [127:0] data_i,         // 128-bit plaintext slice
  input  logic         data_valid_i,   // plaintext slice valid
  input  logic [255:0] key_i,          // 256-bit key
  input  logic [ 95:0] nonce_i,        // 96-bit nonce
  output logic         end_o,          // 20 rounds completed, keystream ready
  output logic [127:0] cipher_o,       // 128-bit ciphertext slice
  output logic         cipher_valid_o  // ciphertext slice valid
);
```

The block counter is hard-wired to `0x00000001`; the constant is the standard `expand 32-byte k` sigma value.

---

## 2. Verification

Verification is bottom-up: every block has a dedicated testbench in `SRC/BENCH/`, checked against the reference vectors documented in the project report, before the top level is exercised.

| Testbench | Unit under test |
|---|---|
| `ARX_tb.sv` | `ARX` |
| `quarterround_tb.sv` | `quarterround` |
| `round_colonne_tb.sv` | `round_colonne` |
| `round_diagonale_tb.sv` | `round_diagonale` |
| `matrix_rotation_tb.sv` | `matrix_rotation` |
| `mux_init_tb.sv` | `mux_init` |
| `reg_state_tb.sv` | `reg_state` |
| `reg_512_tb.sv` | `reg_512` |
| `chacha_bloc_tb.sv` | `chacha_bloc` (full 20-round keystream) |
| `fsm_tb.sv` | `FSM` |
| `chacha20_top_tb.sv` | `chacha20_top` — self-checking, end to end |

`chacha20_top_tb` drives a 100 MHz clock, applies the reference key, nonce and three 128-bit plaintext slices, concatenates the 46-byte ciphertext and compares it with the expected value, printing `Test PASSED` or `Test FAILED` in the transcript. Simulation ends at 530 ns via `$finish`.

Reference stimulus:

```
key_i    = 4e7ced7e860e69aed3a53fefd52a3eec27a09386322fdc9a76a2b5eae921c73a
nonce_i  = d4ac91b9caccf25906e46ce3
block    = 00000001

initial state:
  61707865 3320646e 79622d32 6b206574
  e921c73a 76a2b5ea 322fdc9a 27a09386
  d52a3eec d3a53fef 860e69ae 4e7ced7e
  00000001 06e46ce3 caccf259 d4ac91b9
```

Expected transcript at the end of the run:

```
# Computed Ciphertext: fab0b90f73406abbf0408580ba3ee46c5ee17a42f515954acdecd4eeef62322523b73ceabe5e8e05fc68143022e0
# Expected Ciphertext: fab0b90f73406abbf0408580ba3ee46c5ee17a42f515954acdecd4eeef62322523b73ceabe5e8e05fc68143022e0
# Test PASSED: Computed ciphertext matches expected value.
```

> The stimulus above comes from the course assignment, not from the sample vectors published in RFC 8439 §2.4.2. The algorithm follows RFC 8439; the test vectors are project-specific.

---

## 3. Repository layout

```text
CHACHA20/
├── SRC/
│   ├── RTL/                        # Synthesisable SystemVerilog sources
│   │   ├── chacha_pck.sv           # Package: state_t, rotation_t, FSM states
│   │   ├── ARX.sv
│   │   ├── quartround.sv           # contains module `quarterround`
│   │   ├── round_colonne.sv
│   │   ├── round_diagonale.sv
│   │   ├── matrix_rotation.sv
│   │   ├── mux_init.sv
│   │   ├── reg_state.sv
│   │   ├── chacha_bloc.sv
│   │   ├── reg_512.sv
│   │   ├── compteur_init.sv
│   │   ├── fsm.sv                  # contains module `FSM`
│   │   └── chacha20_top.sv
│   └── BENCH/                      # Testbenches (one per block + top level)
│       ├── ARX_tb.sv
│       ├── quarterround_tb.sv
│       ├── round_colonne_tb.sv
│       ├── round_diagonale_tb.sv
│       ├── matrix_rotation_tb.sv
│       ├── mux_init_tb.sv
│       ├── reg_state_tb.sv
│       ├── reg_512_tb.sv
│       ├── chacha_bloc_tb.sv
│       ├── fsm_tb.sv
│       └── chacha20_top_tb.sv
├── LIB/                            # ModelSim libraries, generated (not tracked)
│   ├── LIB_RTL/
│   └── LIB_BENCH/
├── DOC/
│   └── Rapport_CHACHA20.pdf        # Full project report
├── init_modelsim.txt               # Environment setup (module load), school cluster
├── compile_src.txt                 # Bash script: library creation, compilation, vsim
├── sim.do                          # ModelSim TCL script: compile + elaborate + run
└── README.md
```

Two separate libraries are used: `LIB_RTL` for the design, `LIB_BENCH` for the testbenches. This mirrors the ASIC/FPGA practice of keeping the verification environment out of the deliverable library.

---

## 4. Prerequisites

- **ModelSim** (Intel FPGA / SE edition) or **QuestaSim**, version 2020.4 or later, with SystemVerilog support.
- `vlib`, `vmap`, `vlog`, `vsim` available in the `PATH`.

Check with:

```bash
vsim -version
```

On the school cluster, load the tool first:

```bash
source init_modelsim.txt      # module load mentor/modelsim/2020.4
```

---

## 5. Running the simulation

All commands are run from the `CHACHA20/` directory.

### Method 1 — TCL script (fastest)

```bash
vsim -do sim.do
```

`sim.do` deletes any previous libraries, recreates and maps `LIB_RTL` and `LIB_BENCH`, compiles the package, the RTL and the top-level testbench in dependency order, elaborates `chacha20_top_tb`, adds the signals to the Wave window and runs to completion.

Batch mode, no GUI:

```bash
vsim -c -do sim.do
```

To simulate another block, edit the `TB_FILE` / `TB_TOP` variables at the top of `sim.do`.

### Method 2 — Provided bash script

`compile_src.txt` is the original build script: it rebuilds both libraries, compiles every RTL file and every testbench, then launches `vsim` on the unit selected at the end of the file.

```bash
chmod +x compile_src.txt
./compile_src.txt
```

Only one `vsim` line at the bottom of the script must be uncommented at a time; by default it is `vsim -L lib_rtl lib_bench.chacha20_top_tb`.

### Method 3 — Manual, step by step

**1. Create and map the two libraries**

```tcl
vlib LIB/LIB_RTL
vmap LIB_RTL LIB/LIB_RTL
vlib LIB/LIB_BENCH
vmap LIB_BENCH LIB/LIB_BENCH
```

**2. Compile the package first** — every other file imports `chacha_pck`, so compilation order matters:

```tcl
vlog -sv +acc -svinputport=net -work LIB_RTL SRC/RTL/chacha_pck.sv
```

**3. Compile the RTL, bottom-up**

```tcl
vlog -sv +acc -svinputport=net -work LIB_RTL SRC/RTL/ARX.sv
vlog -sv +acc -svinputport=net -work LIB_RTL SRC/RTL/quartround.sv
vlog -sv +acc -svinputport=net -work LIB_RTL SRC/RTL/round_colonne.sv
vlog -sv +acc -svinputport=net -work LIB_RTL SRC/RTL/round_diagonale.sv
vlog -sv +acc -svinputport=net -work LIB_RTL SRC/RTL/mux_init.sv
vlog -sv +acc -svinputport=net -work LIB_RTL SRC/RTL/matrix_rotation.sv
vlog -sv +acc -svinputport=net -work LIB_RTL SRC/RTL/reg_state.sv
vlog -sv +acc -svinputport=net -work LIB_RTL SRC/RTL/chacha_bloc.sv
vlog -sv +acc -svinputport=net -work LIB_RTL SRC/RTL/reg_512.sv
vlog -sv +acc -svinputport=net -work LIB_RTL SRC/RTL/compteur_init.sv
vlog -sv +acc -svinputport=net -work LIB_RTL SRC/RTL/fsm.sv
vlog -sv +acc -svinputport=net -work LIB_RTL SRC/RTL/chacha20_top.sv
```

**4. Compile the testbench against the RTL library**

```tcl
vlog -sv +acc -svinputport=net -L LIB_RTL -work LIB_BENCH SRC/BENCH/chacha20_top_tb.sv
```

**5. Elaborate**

```tcl
vsim -voptargs=+acc -L LIB_RTL LIB_BENCH.chacha20_top_tb
```

Any other testbench can be elaborated the same way, for example `LIB_BENCH.ARX_tb` or `LIB_BENCH.FSM_tb`, provided it has been compiled into `LIB_BENCH`.

**6. Add signals to the Wave window**

```tcl
add wave -divider "Testbench"
add wave -radix hexadecimal sim:/chacha20_top_tb/*
add wave -divider "DUT internals"
add wave -radix hexadecimal sim:/chacha20_top_tb/dut/*
```

**7. Run**

```tcl
run -all
```

The testbench calls `$finish`, so `run -all` stops on its own at 530 ns. Use `run 100 ns` to advance step by step instead.

**Flag reference**

| Flag | Purpose |
|---|---|
| `-sv` | Enables SystemVerilog (IEEE 1800) parsing |
| `+acc`, `-voptargs=+acc` | Keeps internal signals visible in the Wave window (disables optimisation) |
| `-svinputport=net` | Treats SystemVerilog input ports as nets — required by the packed-array `state_t` ports |
| `-L LIB_RTL` | Makes the design library visible during testbench compilation and elaboration |
| `-c` | Batch mode, no GUI |

---

## 6. Reading the waveforms

1. **View → Wave** if the window is not open, then select signals in the **Objects** pane and right-click → **Add Wave**.
2. Set **Radix → Hexadecimal** on the state and keystream buses — they are unreadable in any other format.
3. **Zoom Full** (`wave zoomfull`), then place cursors to measure latency between `start_i` and `end_o`.

What to check on the top-level waveform:

- `start_i` pulses high and the FSM leaves `Idle`;
- `rotation_s` alternates between `LEFT_SHIFT` and `RIGHT_SHIFT` at every rising edge — one round per cycle;
- `cpt_s` counts 0 → 19 (`0x13`), then `end_o` rises: the keystream is stored in `reg_512`;
- `cpt_s` then counts 0, 1, 2 while `cipher_valid_o` pulses once per 128-bit slice on `cipher_o`;
- intermediate `keystream_o` values during the round loop are meaningless — only the value after the 20th round is valid.

![ChaCha20 top-level simulation waveform](DOC/waveform.png)

---

## 7. Documentation

Complete report — block diagrams, FSM state chart, per-block test vectors, annotated waveform captures, design rationale and limitations:

📄 **[Project report (PDF)](DOC/Rapport_CHACHA20.pdf)**

Reference specification: [RFC 8439 — ChaCha20 and Poly1305 for IETF Protocols](https://www.rfc-editor.org/rfc/rfc8439).

---

## 8. Status and limitations

- ✅ Functionally verified in simulation, per block and end to end; top-level testbench passes with 0 errors.
- ⚠️ Simulation only — the design has not been synthesised, placed and routed or timing-closed. No area, frequency or power figures are claimed.
- ⚠️ No side-channel countermeasures (DPA, fault injection). Teaching implementation; do not use to protect real secrets.
- ⚠️ Block counter fixed to `0x00000001` and message length fixed to 46 bytes (three 128-bit slices); multi-block streaming and Poly1305 authentication are out of scope.

---

## 9. Author

**Adou GNAPOU** — ISMIN, Mines Saint-Étienne (EI25)
Digital Systems Design, 2025–2026 — supervised by Prof. Jean-Baptiste Rigaud.
