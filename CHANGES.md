# Changes

## 2026-12-26

The original `Owner` headers are kept in every file. Files changed here carry a
`Modified` line, as section 5(a) of the GPL-3.0 licence asks.

The changes were checked by simulation.

### Bugs fixed

| File | Problem | Fix |
|---|---|---|
| `Instruction_Memory.sv` | `TopLevel` used this module but it was not in the repository, so the design did not compile | Added |
| `ALU.sv` | `SRA`/`SRAI` shifted in zeros because the operand was unsigned | `$signed(SrcA) >>> SrcB[4:0]` |
| `ALU.sv` | `SRL` used all 32 bits of the shift amount | Use `SrcB[4:0]` |
| `LoadStore_Unit.sv` | `SB` and `SH` took their data from the wrong byte lane at non-zero offsets | Always store `rdata2[7:0]` / `rdata2[15:0]` |
| `Data_Memory.sv` | The byte address was used directly as a word index | Index with `addr[..:2]` |
| `Register_file.sv` | `[30:0]` left out register x31 | `[31:1]`, x0 reads as zero |
| `MuxPC.sv` | `JALR` did not clear bit 0 of the target | Clear it |
| `Register_file.sv`, `Data_Memory.sv` | Writes happened on the falling edge. The register value changed in the middle of the cycle, so `jalr x1, 0(x1)` jumped to the wrong address | Write on the rising edge |
| `controller.sv`, `MuxResult.sv`, `LoadStore_Unit.sv` | Missing defaults inferred latches | Defaults added; an unknown opcode is a NOP |

### Tests added

`TopLevel_tb.sv` only toggled the clock. It now checks its result, and
`sim/run_tests.sh` also runs the official
[riscv-tests](https://github.com/riscv-software-src/riscv-tests) `rv32ui` suite.

Result: GCD program passes, 41 of 41 `rv32ui` tests pass. Two tests are not run:
`fence_i` (program memory is separate and read-only here) and `ma_data`
(misaligned access is not supported).
