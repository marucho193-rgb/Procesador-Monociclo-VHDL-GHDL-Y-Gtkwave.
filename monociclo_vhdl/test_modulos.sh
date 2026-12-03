#!/usr/bin/env bash
# Ejecutar desde monociclo_vhdl/. Cada modulo se analiza en su carpeta.
set -euo pipefail
for m in PC MuxPC IM RU IU ALU BU DM CU; do
  echo "=== Testbench $m ==="
  (
    cd "$m"
    ghdl -a --std=08 "$m.vhd" "${m}_tb.vhd"
    ghdl -e --std=08 "${m}_tb"
    ghdl -r --std=08 "${m}_tb" --assert-level=error --vcd="${m}_tb.vcd" --stop-time=2us
  )
done
echo "Todos los testbenches individuales finalizaron sin assertions de error."
