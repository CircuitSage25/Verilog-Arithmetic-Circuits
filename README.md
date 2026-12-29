# Four-bit arithmetic in Verilog

[![Verilog RTL](assets/verilog.svg)](rtl/design.v) [![RTL and gate-level regression](https://github.com/CircuitSage25/Verilog-Arithmetic-Circuits/actions/workflows/verify.yml/badge.svg?branch=main)](https://github.com/CircuitSage25/Verilog-Arithmetic-Circuits/actions/workflows/verify.yml)

Compare ripple-carry and carry-lookahead addition, then check how a four-bit arithmetic unit reports signed overflow and unsigned carry.

[**Verilog RTL**](rtl/design.v) · [SystemVerilog testbench](tb/bench.sv) · [Required](#simulation-results-required) · [Observed](#simulation-results-observed) · [Run logs](results/summary.txt)

## 1,024 input vectors checked

Adding `0111 + 0001` sets overflow without carry. Adding `1111 + 0001` sets carry without overflow.

## Simulation Results (Required)

The annotated reference below pairs the test requirements with the original simulation output.

Adding `0xF` and `0x1` with no carry in must produce zero in four bits, a carry and no signed overflow.

![Annotated reference for Four-bit arithmetic](results/simulation.png)

## Simulation Results (Observed)

Native GTKWave 3.3.121 capture from the Icarus Verilog simulation. Marker times are in nanoseconds and bus values are hexadecimal.

**964.5 ns** · Both adders show `0x10`. The low nibble is `0`, `carry_borrow=1`, `zero=1` and `overflow=0`.

![GTKWave capture of Four-bit arithmetic](results/gtkwave.png)

<details>
<summary>Reopen this waveform in GTKWave</summary>

After installing the project dependencies and GTKWave, run `make verify` from the repository root. Open the generated trace with the saved signal layout and marker.

```sh
gtkwave -6 -r results/gtkwave.rc build/trace.vcd results/gtkwave.gtkw
```

</details>

## Architecture and operating rules

```mermaid
flowchart LR
  A[Operands and carry] --> R[Ripple adder]
  A --> L[Lookahead adder]
  A --> H[One-bit primitives]
  A --> X[Conditional complement]
  S[Subtract] --> X
  X --> U[Lookahead arithmetic unit]
  U --> F[Result and flags]
```

Half and full adders and subtractors operate on bit zero. Their two-bit outputs put carry or borrow above the low result. The four-bit ripple adder chains full adders. The lookahead adder expands each carry directly from bit generate `g = a & b` and propagate `p = a ^ b` using the recurrence `c[i+1] = g[i] | (p[i] & c[i])`.

| sub | Operation | Meaning of ci | Flag |
|---|---|---|---|
| 0 | A + B + ci | Carry in | Carry out |
| 1 | A − B − ci | Borrow in | Borrow out |

For subtraction, the unit adds A, complemented B and the complement of ci. The low four bits wrap modulo 16. The `overflow` flag indicates a mathematical signed result outside −8…7. `zero` tests the wrapped result. `ripple` and `lookahead` always expose the five-bit addition, regardless of mode.

## How the testbench works

All 16 × 16 operand pairs run with both input carries and both modes. Integer arithmetic supplies the reference. The bench subtracts 16 from high-bit-set operands before testing the signed range. It checks primitive outputs, both raw sums, the wrapped result and every status bit.

```text
PASS 1024 vectors | 512 add | 512 subtract | carry, borrow, overflow, zero
```

| Check | Recorded output |
|---|---|
| RTL simulation | [Icarus 12.0](results/rtl.log) · [Verilator 5.032](results/verilator.log) |
| Generic synthesis | [Yosys 0.52 cell counts](results/synthesis.txt) |
| Netlist simulation | [Icarus replay](results/netlist.log) |

**Fault injection** · The bench detected an inverted carry flag, a missing first-stage carry and an overflow flag stuck at zero. The [fault log](results/faults.txt) shows the expected failures from these temporary copies. The unmodified design passed all three simulation runs.

## Run the tests

From the repository root on Linux, use `make sim` for an Icarus trace or `make verify` for the full regression, including fault injection. Open `build/trace.vcd` or `build/netlist.vcd` in GTKWave.

<details>
<summary><strong>Install dependencies and reproduce the annotated reference</strong></summary>

Use Python 3.10+, GNU Make, a C++ compiler and Verilator 5 with timing support. On Ubuntu 24.04 or Debian 13, from the repository root, run

```sh
sudo apt-get update
sudo apt-get install -y make g++ python3 iverilog verilator yosys gtkwave
make sim                  # Icarus and VCD
make verify               # both simulators, synthesis, netlist, faults and docs
gtkwave -6 -r results/gtkwave.rc build/trace.vcd results/gtkwave.gtkw
```

For a fresh annotated reference, install Playwright in a Python virtual environment, run `python -m playwright install chromium` and use `make capture`. The script uses system Chromium if available. It leaves the GTKWave capture unchanged.

[RTL](rtl/design.v) contains the hardware. [Testbench](tb/bench.sv) holds the reference checks. [Scripts](scripts/) automate builds, documentation checks and trace rendering. Local outputs including `netlist.vcd` stay under ignored `build/`.

GitHub language statistics cover the Verilog implementation. The SystemVerilog testbench and Python automation are included in the repository and excluded from the language breakdown.

</details>

## Limits and next experiment

Four-bit width only. Optimization can merge equivalent ripple and lookahead logic. Generic synthesis cannot establish which circuit is faster. The tests use simulation only.

Map the two architectures separately to one library with identical constraints and compare critical paths. Generic cell counts can include scope metadata and do not establish physical area, power or timing.

## RTL and netlist comparison

`make verify` [compares the traces](scripts/compare.py) of all 10 monitored outputs from time zero. It checks settled values and transition times, including X and Z bits, and reports the first difference. See `build/comparison.txt` for the interval checked. This covers the simulated inputs with zero gate delays.

## Interview questions

Why can 7 + 1 overflow with no carry? Why invert the final carry when reporting borrow?

## References and license

[Icarus documentation](https://steveicarus.github.io/iverilog/) · [Verilator guide](https://verilator.org/guide/latest/) · [Yosys documentation](https://yosyshq.readthedocs.io/projects/yosys/en/latest/) · [MIT](LICENSE)

[Portfolio](https://github.com/CircuitSage25/ECE-Engineering-Portfolio) · [Digital logic results](https://github.com/CircuitSage25/ECE-Engineering-Portfolio/blob/main/DIGITAL_LOGIC_RESULTS.md) · [Verilog-Digital-Logic-Library](https://github.com/CircuitSage25/Verilog-Digital-Logic-Library)
