@echo off
REM Ejecutar desde monociclo_vhdl\ para resolver IM\instructions.txt.
setlocal

ghdl -a --std=08 tb_helpers_pkg.vhd || exit /b 1
ghdl -a --std=08 PC/PC.vhd || exit /b 1
ghdl -a --std=08 MuxPC/MuxPC.vhd || exit /b 1
ghdl -a --std=08 IM/IM.vhd || exit /b 1
ghdl -a --std=08 RU/RU.vhd || exit /b 1
ghdl -a --std=08 IU/IU.vhd || exit /b 1
ghdl -a --std=08 ALU/ALU.vhd || exit /b 1
ghdl -a --std=08 BU/BU.vhd || exit /b 1
ghdl -a --std=08 DM/DM.vhd || exit /b 1
ghdl -a --std=08 CU/CU.vhd || exit /b 1
ghdl -a --std=08 monociclo.vhd || exit /b 1
ghdl -a --std=08 monociclo_tb.vhd monociclo_instr_tb.vhd || exit /b 1

ghdl -e --std=08 monociclo_tb || exit /b 1
ghdl -r --std=08 monociclo_tb --assert-level=error --vcd=monociclo_tb.vcd --stop-time=1000ns || exit /b 1
copy /Y monociclo_tb.vcd ..\monociclo_tb.vcd > nul

ghdl -e --std=08 monociclo_instr_tb || exit /b 1
ghdl -r --std=08 monociclo_instr_tb --assert-level=error --vcd=monociclo_instr_tb.vcd --stop-time=100ns || exit /b 1

echo VCD completo: monociclo_tb.vcd y ..\monociclo_tb.vcd
echo VCD individual: monociclo_instr_tb.vcd
echo Abrir con: gtkwave monociclo_tb.vcd
endlocal
