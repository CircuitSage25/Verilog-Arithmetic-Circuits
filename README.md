# Arithmetic circuits

**CircuitSage25 · Day 1 · Project 02/50** · [ECE-Engineering-Portfolio](https://github.com/CircuitSage25/ECE-Engineering-Portfolio)

Compare two carry architectures and distinguish an unsigned carry or borrow from signed overflow. The top module `arithmetic` exposes both sums and the selected operation.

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

For subtraction, the unit adds A, complemented B and the complement of ci. The low four bits wrap modulo 16. The signed overflow flag `overflow` indicates a mathematical signed result outside −8…7. `zero` tests the wrapped result. `ripple` and `lookahead` always expose the five-bit addition, regardless of mode.

## Verification and measured results

All 16 × 16 operand pairs run with both input carries and both modes. Integer arithmetic supplies the reference. The bench subtracts 16 from high-bit-set operands before testing the signed range. It checks primitive outputs, both raw sums, the wrapped result and every status bit.

```text
PASS 1024 vectors | 512 add | 512 subtract | carry, borrow, overflow, zero
```

At 961 ns, F + 0 + 1 produces 10 hex. The low result is zero and carry is set. The signed interpretation is −1 + 1, so overflow stays clear.

![Simulation waveform and Icarus run log](results/simulation.png)

The screenshot captures a selected interval from the Icarus VCD and the full-run console summary. The horizontal scale is simulation time. Bus values are hexadecimal. X denotes an unknown value before initialization.

| Check | Evidence |
|---|---|
| Icarus Verilog 12.0, self-checking RTL | [Run log](results/rtl.log) |
| Verilator 5.032, lint and independent RTL execution | [Run log](results/verilator.log) |
| Yosys 0.52, generic synthesis and structural checks | [Cell breakdown](results/synthesis.txt) |
| Icarus replay of the synthesized netlist | [Run log](results/netlist.log) |

As a negative control, [three deliberately faulty variants](results/faults.txt) each compiled and then triggered a testbench failure. Run `python3 scripts/faults.py` to repeat this check in temporary directories. The failures in that log are expected.

Each clean execution runs the same assertions and must produce the same summary. The [versioned summary](results/summary.txt) records all three runs. Generic cell statistics can include scope metadata. They do not measure device utilization, area, power or timing.

## Reproduce on Linux

Use Python 3.10+, GNU Make, a C++ compiler and Verilator 5 with timing support. On Ubuntu 24.04 or Debian 13, from the repository root, run

```sh
sudo apt-get update
sudo apt-get install -y make g++ python3 iverilog verilator yosys gtkwave
make sim                  # Icarus and VCD
make verify               # both simulators, synthesis, gate replay and docs
gtkwave build/trace.vcd   # optional graphical inspection
```

For a fresh screenshot, install Playwright in a Python virtual environment, run `python -m playwright install chromium` and use `make capture`. The script uses system Chromium if available. It refreshes the files under `results/`.

[RTL](rtl/design.v) contains the hardware. [Testbench](tb/bench.sv) holds the reference checks. [Scripts](scripts/) automate builds, documentation checks and trace rendering. Local outputs including `netlist.vcd` stay under ignored `build/`.

## Limits and next experiment

Four-bit width only. Optimization can merge equivalent ripple and lookahead logic. Generic synthesis cannot establish which circuit is faster. No board test was performed.

Map the two architectures separately to one library with identical constraints and compare critical paths.

## Interview questions

Why can 7 + 1 overflow with no carry? Why invert the final carry when reporting borrow?

## References and license

[Icarus documentation](https://steveicarus.github.io/iverilog/) · [Verilator guide](https://verilator.org/guide/latest/) · [Yosys documentation](https://yosyshq.readthedocs.io/projects/yosys/en/latest/) · [MIT](LICENSE)

Related project · [Verilog-Digital-Logic-Library](https://github.com/CircuitSage25/Verilog-Digital-Logic-Library)
