# RISCV_Single_Cycle

A single-cycle RV32I processor in SystemVerilog: 32-bit datapath, separate
program and data memories, with arithmetic, logic, load/store, branch and jump
instructions. There are no CSRs, traps or `ECALL`.

![Datapath](docs/datapath.png)

## Run the tests

Needs Icarus Verilog, a RISC-V GCC and a checkout of `riscv-tests`.

```bash
git clone --recursive https://github.com/riscv-software-src/riscv-tests
RISCV_TESTS=$PWD/riscv-tests CROSS=riscv64-unknown-elf- sim/run_tests.sh
```

The script runs a GCD program and the official `rv32ui` tests, and prints a pass
or fail line. Current result: 41 of 41 pass. `fence_i` and `ma_data` are not run,
see [CHANGES.md](CHANGES.md).

GCD program running, from the original design (`gcd(10, 50) = 10`):

![Waveform](docs/gcd_waveform.png)

## Known limits

- One instruction per clock, so the clock period has to cover the slowest path
  (a load: program memory, register file, ALU, data memory, write-back).
- Memories read asynchronously, which does not map to FPGA block RAM.
- Misaligned loads and stores are not detected.

## Licence

GPL-3.0, see [LICENSE](LICENSE).
