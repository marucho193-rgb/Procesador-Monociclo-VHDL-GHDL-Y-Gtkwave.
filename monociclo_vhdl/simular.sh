#!/usr/bin/env bash
# Ejecutar desde monociclo_vhdl/ para resolver IM/instructions.txt.
set -euo pipefail

# Analisis de todos los fuentes, en orden de dependencias.
ghdl -a --std=08 tb_helpers_pkg.vhd
ghdl -a --std=08 PC/PC.vhd
ghdl -a --std=08 MuxPC/MuxPC.vhd
ghdl -a --std=08 IM/IM.vhd
ghdl -a --std=08 RU/RU.vhd
ghdl -a --std=08 IU/IU.vhd
ghdl -a --std=08 ALU/ALU.vhd
ghdl -a --std=08 BU/BU.vhd
ghdl -a --std=08 DM/DM.vhd
ghdl -a --std=08 CU/CU.vhd
ghdl -a --std=08 monociclo.vhd
ghdl -a --std=08 monociclo_tb.vhd monociclo_instr_tb.vhd

# Simulacion completa: assertions + VCD.
ghdl -e --std=08 monociclo_tb
ghdl -r --std=08 monociclo_tb --assert-level=error --vcd=monociclo_tb.vcd --stop-time=1000ns
cp monociclo_tb.vcd ../monociclo_tb.vcd

# Prueba enfocada del primer ADDI para generar una traza corta independiente.
ghdl -e --std=08 monociclo_instr_tb
ghdl -r --std=08 monociclo_instr_tb --assert-level=error --vcd=monociclo_instr_tb.vcd --stop-time=100ns

echo "VCD completo: monociclo_tb.vcd y ../monociclo_tb.vcd"
echo "VCD de instruccion individual: monociclo_instr_tb.vcd"
echo "Abrir con: gtkwave monociclo_tb.vcd"
