#!/usr/bin/env bash
# Run the GCD program and the official rv32ui tests on the single-cycle core.
# Needs iverilog, a RISC-V GCC and a checkout of riscv-software-src/riscv-tests.
#   RISCV_TESTS=/path/to/riscv-tests CROSS=riscv64-unknown-elf- sim/run_tests.sh
set -u
cd "$(dirname "$0")/.."
T=${RISCV_TESTS:?set RISCV_TESTS to a riscv-tests checkout}; CROSS=${CROSS:-riscv64-unknown-elf-}
mkdir -p build
iverilog -g2012 -o build/sim.vvp *.sv 2> build/compile.log || { cat build/compile.log; exit 1; }
vvp -n build/sim.vvp | grep -E 'PASS|FAIL'
pass=0; total=0
for f in $T/isa/rv32ui/*.S; do
  n=$(basename $f .S)
  # fence_i writes to program memory (separate here); ma_data needs misaligned access
  [[ $n == fence_i || $n == ma_data ]] && continue
  total=$((total+1))
  ${CROSS}gcc -march=rv32i -mabi=ilp32 -nostdlib -nostartfiles -Isim -I$T/isa/macros/scalar \
    -Wl,-Ttext=0,-Tdata=0x2000 -Wl,--no-warn-rwx-segments,--no-relax $f -o build/$n.elf || continue
  ${CROSS}objcopy -O verilog --verilog-data-width=4 build/$n.elf build/$n.hex
  if vvp -n build/sim.vvp +image=build/$n.hex | tee build/$n.log | grep -q ^PASS; then pass=$((pass+1)); else grep FAIL build/$n.log; fi
done
echo "rv32ui: $pass of $total passed"
[[ $pass -eq $total ]]
