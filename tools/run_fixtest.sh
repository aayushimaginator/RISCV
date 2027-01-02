#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
CROSS="${CROSS:-riscv64-unknown-elf-}"
OUT=build/fixtest
PORT="${PORT:-/dev/ttyUSB1}"
if [ "${1:-sim}" = "board" ]; then
    tools/build_hw_image.sh fixtest firmware/fixtest.c -march=rv32i_zifencei
    vivado -mode batch -nojournal -nolog -source scripts/program.tcl -tclargs build/fixtest.bit | tail -n 15
    picocom -b 115200 "$PORT"
    exit 0
fi
mkdir -p "$OUT"
${CROSS}gcc -march=rv32i_zifencei -mabi=ilp32 -nostdlib -nostartfiles -ffreestanding -O1 -Wall -Wextra -T firmware/link.ld firmware/start.S firmware/fixtest.c -o "$OUT/fixtest.elf"
${CROSS}objcopy -O binary "$OUT/fixtest.elf" "$OUT/fixtest.bin"
python3 firmware/makehex.py "$OUT/fixtest.bin" "$OUT/fixtest.hex"
iverilog -g2012 -DHEXFILE="\"$OUT/fixtest.hex\"" -o "$OUT/sim.vvp" rtl/soc_top_rv32i.v rtl/rv32i_core.v rtl/rv32i_decoder.v rtl/rv32i_immgen.v rtl/rv32i_regfile.v rtl/rv32i_alu.v rtl/rv32i_branch_cmp.v rtl/rv32i_lsu.v rtl/ram_lutram.v rtl/uart_tx.v rtl/uart_rx.v rtl/seg7_driver.v rtl/mul32.v tb/soc_selftest_tb.v
vvp "$OUT/sim.vvp" | tee "$OUT/sim.log"
grep -q "SELFTEST SIM PASS" "$OUT/sim.log"
echo "RUN_FIXTEST: PASS"
