@echo off
REM Ejecuta los nueve testbenches individuales con GHDL desde CMD.
REM Puede ejecutarse desde cualquier carpeta; usa como base la ubicacion de este .bat.
setlocal EnableExtensions

cd /d "%~dp0"
if errorlevel 1 (
    echo ERROR: no se pudo acceder a la carpeta del proyecto.
    exit /b 1
)

for %%M in (PC MuxPC IM RU IU ALU BU DM CU) do (
    echo.
    echo ========== Testbench %%M ==========
    call :run_module %%M
    if errorlevel 1 goto :failed
)

echo.
echo ================================================
echo TODOS LOS TESTBENCH INDIVIDUALES FINALIZARON.
echo Se generaron los VCD dentro de cada carpeta de modulo.
echo ================================================
exit /b 0

:run_module
pushd "%~dp0%~1"
if errorlevel 1 (
    echo ERROR: no se encontro la carpeta %~1.
    exit /b 1
)

ghdl -a --std=08 "%~1.vhd" "%~1_tb.vhd"
if errorlevel 1 goto :module_error

ghdl -e --std=08 "%~1_tb"
if errorlevel 1 goto :module_error

ghdl -r --std=08 "%~1_tb" --assert-level=error --vcd="%~1_tb.vcd" --stop-time=2us
if errorlevel 1 goto :module_error

popd
exit /b 0

:module_error
echo ERROR: fallo la prueba del modulo %~1.
popd
exit /b 1

:failed
echo.
echo La secuencia se detuvo porque al menos un testbench fallo.
exit /b 1
