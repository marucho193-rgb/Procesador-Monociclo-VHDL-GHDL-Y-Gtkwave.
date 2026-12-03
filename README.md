# Procesador RISC-V RV32I monociclo en VHDL

Proyecto final de **Arquitectura de Computadores** — Universidad Tecnológica de Pereira, período 2026-I.

**Integrantes:** Dayro Robledo Quintero, Juan Diego Marulanda Ballesteros y Juan Diego Agudelo Durán

Este repositorio contiene el diseño de un procesador monociclo RV32I, sus nueve módulos, testbenches individuales, el testbench integral, el programa de prueba, las herramientas de ensamblado y la documentación del proyecto.

## 1. Contenido y estructura

```text
ProyectoFinal_Apellido1_Apellido2/
├── monociclo_vhdl/
│   ├── PC/       PC.vhd, PC_tb.vhd
│   ├── MuxPC/    MuxPC.vhd, MuxPC_tb.vhd
│   ├── IM/       IM.vhd, IM_tb.vhd, instructions.txt
│   ├── RU/       RU.vhd, RU_tb.vhd
│   ├── IU/       IU.vhd, IU_tb.vhd
│   ├── ALU/      ALU.vhd, ALU_tb.vhd
│   ├── BU/       BU.vhd, BU_tb.vhd
│   ├── DM/       DM.vhd, DM_tb.vhd
│   ├── CU/       CU.vhd, CU_tb.vhd
│   ├── monociclo.vhd
│   ├── monociclo_tb.vhd
│   ├── monociclo_instr_tb.vhd
│   ├── tb_helpers_pkg.vhd
│   ├── simular.bat
│   ├── simular.sh
│   ├── test_modulos.bat
│   └── test_modulos.sh
├── herramientas/
│   ├── asm_rv32i.py
│   ├── programa.s
│   └── modelo_referencia.txt
├── capturas/
|   |──Capturas_instrucciones 
│    
├── monociclo_tb.vcd
├── informe.pdf
├── informe.tex              (fuente LaTeX, si se entrega junto al PDF)
├── .gitignore
└── README.md
```

Los archivos VCD de los testbenches individuales se generan en las carpetas de cada módulo. `monociclo_tb.vcd` en la raíz es la traza integral que se conserva como evidencia de la entrega; el script también deja una copia de trabajo dentro de `monociclo_vhdl/`.

El top-level conserva las interfaces del proyecto base. La IU identifica el formato a partir del opcode de la instrucción; la CU entrega `ru_wr`, `ru_data_src`, `alu_op`, `alu_a_src`, `alu_b_src`, `br_op`, `dm_wr` y `dm_ctrl`. Para `BrOp` se conserva la codificación compacta de cuatro bits de esta implementación: `0000` indica que no se solicita salto, `0001` corresponde a JAL y las ramas usan `1` concatenado con `funct3`. Por ejemplo, BNE utiliza `1001`.

## 2. Subconjunto implementado

- **Tipo R:** ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT y SLTU.
- **Tipo I:** ADDI, ANDI, ORI, XORI, SLLI, SRLI, SRAI, SLTI y SLTIU.
- **Load (formato I):** LB, LH, LW, LBU y LHU.
- **Store (formato S):** SB, SH y SW.
- **Branch (formato B):** BEQ, BNE, BLT, BGE, BLTU y BGEU.
- **Tipo U:** LUI.
- **Tipo J:** JAL.

### Codificación de `ALUOp`

Se utiliza la codificación de la Tabla 3.5 del libro *Arquitectura de Computadoras con RISC-V* (Editorial UTP, 2022):

| `ALUOp` | Operación | `ALUOp` | Operación |
|---|---|---|---|
| `0000` | ADD | `1000` | SUB |
| `0001` | SLL | `0101` | SRL |
| `1101` | SRA | `0010` | SLT |
| `0011` | SLTU | `0100` | XOR |
| `0110` | OR | `0111` | AND |
| `1010` | PASS_B (usada por LUI) | | |

El bit `funct7(5)` distingue SUB de ADD y SRA de SRL en las operaciones de desplazamiento. En instrucciones I aritméticas que no son shifts, esos bits pertenecen al inmediato y no deben interpretarse como `funct7`.

### Señal `DMCtrl`

| `DMCtrl` | Acceso |
|---|---|
| `000` | Byte con extensión de signo |
| `001` | Halfword con extensión de signo |
| `010` | Word |
| `100` | Byte con extensión de cero |
| `101` | Halfword con extensión de cero |

## 3. Organización y comportamiento temporal de los módulos

El procesador combina bloques secuenciales y bloques combinacionales. Los bloques secuenciales actualizan su estado en un flanco del reloj; los combinacionales calculan sus salidas a partir de las entradas y señales de control, sin esperar un flanco.

| Módulo | Función | Comportamiento temporal |
|---|---|---|
| **PC** | Conserva la dirección de la instrucción actual y entrega el valor al resto del datapath. | Secuencial síncrono: registro de 32 bits actualizado en el flanco ascendente; el reset del diseño es síncrono. |
| **MuxPC** | Selecciona entre `PC+4` y la dirección de destino de un salto. | Combinacional: la salida cambia cuando cambian sus entradas o la selección. |
| **IM** | Entrega la instrucción ubicada en la dirección solicitada. La ROM se inicializa al elaborar el diseño leyendo `IM/instructions.txt` mediante `textio`. | Lectura combinacional en tiempo de simulación; la carga del archivo ocurre durante la inicialización/elaboración, no como una escritura de programa en cada ciclo. |
| **RU** | Banco de 32 registros de 32 bits, con dos puertos de lectura y uno de escritura. `x0` siempre se lee como cero y no debe modificarse. | Mixto: lectura combinacional y escritura secuencial en el flanco ascendente cuando `ru_wr` está habilitada. |
| **IU** | Construye y extiende los inmediatos de los formatos I, S, B, U y J. | Combinacional: arma el inmediato a partir de los bits de la instrucción. |
| **ALU** | Ejecuta operaciones aritméticas, lógicas, comparaciones y desplazamientos. | Combinacional: calcula `alu_res` a partir de los operandos y `alu_op`. |
| **BU** | Evalúa las condiciones de branch y la selección de salto incondicional JAL. | Combinacional: determina `br_taken` y participa en la selección de la próxima dirección. |
| **DM** | Almacena datos direccionados por byte y permite accesos byte, halfword y word, con o sin extensión de signo. | Mixto: lectura combinacional y escritura secuencial controlada por reloj y `dm_wr`. |
| **CU** | Decodifica opcode, `funct3` y, cuando aplica, `funct7` para generar las señales de control. | Combinacional: actualiza las señales de control según la instrucción presente. |

La escritura del PC, del banco de registros y de la memoria de datos cambia el estado del procesador en los flancos activos correspondientes. En cambio, la selección de multiplexores, la generación del inmediato, la decodificación, las operaciones de ALU y las condiciones de branch se resuelven combinacionalmente durante el ciclo.

## 4. Programa de prueba

El programa ensamblador se encuentra en `herramientas/programa.s`. Su codificación se genera con el script `herramientas/asm_rv32i.py`. El programa incluye las siete familias del subconjunto implementado, contiene **43 palabras estáticas** y ejecuta **49 instrucciones dinámicas** debido a las iteraciones del ciclo de suma. Finaliza con `jal x0,0` en `PC = 0xA8`, que mantiene el procesador en esa dirección.

Para regenerar `instructions.txt`, ejecute desde la raíz del proyecto:

```cmd
python herramientas\asm_rv32i.py herramientas\programa.s monociclo_vhdl\IM\instructions.txt
```

El ensamblador presenta el mnemónico y la palabra hexadecimal de cada instrucción y calcula un estado de referencia. Ese modelo Python sirve como comprobación independiente del programa; los resultados de la simulación VHDL se deben confirmar con GHDL y el testbench integral.

### Instrucciones representativas

| Dirección | Palabra hexadecimal | Instrucción | Opcode `[6:0]` | Efecto esperado |
|---:|---:|---|---|---|
| `0x00` | `00500093` | `addi x1,x0,5` | `0010011` | `x1 = 5` |
| `0x08` | `00110133` | `add x2,x2,x1` | `0110011` | acumula la suma en `x2` |
| `0x10` | `FE009CE3` | `bne x1,x0,-8` | `1100011` | vuelve a `0x08` mientras `x1 != 0` |
| `0x14` | `00202023` | `sw x2,0(x0)` | `0100011` | guarda `0x0F` desde la dirección 0 |
| `0x18` | `00002183` | `lw x3,0(x0)` | `0000011` | `x3 = 0x0000000F` |
| `0x1C` | `12345237` | `lui x4,0x12345` | `0110111` | `x4 = 0x12345000` |
| `0x30` | `00800223` | `sb x8,4(x0)` | `0100011` | escribe `0xFF` en memoria `[4]` |
| `0x34` | `00400483` | `lb x9,4(x0)` | `0000011` | `x9 = 0xFFFFFFFF` por extensión de signo |
| `0x38` | `00404503` | `lbu x10,4(x0)` | `0000011` | `x10 = 0x000000FF` por extensión de cero |
| `0x40` | `0034C463` | `blt x9,x3,8` | `1100011` | toma el salto si `-1 < 15` |
| `0x48` | `008006EF` | `jal x13,8` | `1101111` | `x13 = 0x4C`; salta a `0x50` |
| `0x54` | `00701623` | `sh x7,12(x0)` | `0100011` | escribe `E1 00` en memoria `[12..13]` |
| `0x58` | `00C05803` | `lhu x16,12(x0)` | `0000011` | `x16 = 0x000000E1` |
| `0xA8` | `0000006F` | `jal x0,0` | `1101111` | mantiene el PC en `0xA8` |

### Resultados observados en la ejecución del proyecto

En la salida de GHDL compartida por el equipo, el testbench integral finalizó con `PC = 0x000000A8` y reportó como correctos los registros comprobados. Entre los valores más representativos se encuentran:

| Registro | Valor hexadecimal |
|---|---:|
| `x2` | `0000000F` |
| `x3` | `0000000F` |
| `x4` | `12345000` |
| `x5` | `1234500F` |
| `x6` | `000000F0` |
| `x7` | `000000E1` |
| `x8`, `x9` | `FFFFFFFF` |
| `x10` | `000000FF` |
| `x13` | `0000004C` |
| `x16` | `000000E1` |
| `x20` | `00000078` |
| `x22` | `000000AA` |

La lectura de memoria reportada fue:

```text
mem[0:16] = 0f 00 00 00 ff 00 00 00 00 00 00 00 e1 00 00 00
```

El equipo también ejecutó `test_modulos.bat` en Windows CMD. Los nueve testbenches terminaron y `CU_tb` completó las decodificaciones después del ajuste de `DMCtrl` para que las instrucciones que no acceden a memoria mantengan esa señal en `000`.

Durante la simulación integral se observaron advertencias iniciales de `numeric_std` a `0 ms` relacionadas con valores indeterminados (`metavalue`) antes de que se estabilicen las señales. En la ejecución compartida, estas advertencias no detuvieron la simulación y el testbench terminó correctamente. Conviene conservar esta observación en el registro de pruebas y evitar presentar las advertencias como errores fatales.

## 5. Carga de `instructions.txt`

`IM/IM.vhd` utiliza `textio` durante la elaboración del diseño. La ruta predeterminada es `IM/instructions.txt`, relativa al directorio actual. Por esta razón, **GHDL debe ejecutarse desde `monociclo_vhdl/`**.

Formato obligatorio: un byte binario por línea, cuatro líneas consecutivas por instrucción; el primer byte escrito es el byte más significativo de la palabra. Por ejemplo, `addi x1,x0,5` (`0x00500093`) se almacena así:

```text
00000000
01010000
00000000
10010011
```

Cuando se modifique `herramientas/programa.s`, regenere `monociclo_vhdl/IM/instructions.txt` desde la raíz y ejecute de nuevo la simulación desde `monociclo_vhdl/`. No ejecute GHDL desde la raíz sin ajustar la ruta `FILE_NAME` del módulo IM.

## 6. Instalación de herramientas

### Windows 10/11

Se recomienda trabajar desde **CMD** o la terminal CMD de Visual Studio Code. GHDL debe estar agregado al `Path`.

Instalación de GHDL mediante `winget` (PowerShell o Windows Terminal):

```powershell
winget install --id ghdl.ghdl.ucrt64.mcode -e --accept-package-agreements --accept-source-agreements
```

Cierre y vuelva a abrir la terminal y compruebe:

```cmd
ghdl --version
```

GTKWave se instala manualmente. Descargue el paquete para Windows desde <https://sourceforge.net/projects/gtkwave/files/>, descomprímalo en una ruta fija —por ejemplo `C:\gtkwave`— y agregue `C:\gtkwave\bin` al `Path`. Compruebe:

```cmd
gtkwave --version
```

### Debian, Ubuntu y Pop!_OS

```bash
sudo apt update
sudo apt install ghdl gtkwave

ghdl --version
gtkwave --version
```

## 7. Pruebas individuales de los nueve módulos

Las pruebas individuales permiten comprobar cada entidad sin ejecutar todo el procesador. Desde la carpeta `monociclo_vhdl/`:

**Windows CMD (recomendado para este proyecto):**

```cmd
test_modulos.bat
```

El script analiza, elabora y ejecuta los testbenches de `PC`, `MuxPC`, `IM`, `RU`, `IU`, `ALU`, `BU`, `DM` y `CU`. Genera un archivo VCD en la carpeta del módulo correspondiente. En la ejecución reportada por el equipo, los nueve testbenches finalizaron correctamente.

**Linux, WSL o Git Bash:**

```bash
./test_modulos.sh
```

Si en Windows el comando `bash --version` devuelve un error de WSL indicando que no encuentra `/bin/bash`, no utilice `test_modulos.sh` desde esa terminal: ejecute `test_modulos.bat` directamente en CMD.

### Ejemplo: prueba individual de la ALU

Desde `monociclo_vhdl/`:

```cmd
cd ALU
ghdl -a --std=08 ALU.vhd ALU_tb.vhd
ghdl -e --std=08 ALU_tb
ghdl -r --std=08 ALU_tb --assert-level=error --vcd=ALU_tb.vcd --stop-time=2us
gtkwave ALU_tb.vcd
cd ..
```

Repita sustituyendo `ALU` por el módulo que se desea revisar. Para `IM`, mantenga el directorio de trabajo en `IM/`, porque su testbench abre `instructions.txt` mediante una ruta relativa.

## 8. Verificación integral y capturas GTKWave

El testbench `monociclo_tb` ejecuta el programa completo. El VCD integral permite observar cómo interactúan los módulos durante cada instrucción. Para revisar la ejecución, agregue señales como:

- **Nivel del testbench:** `clk`, `rst`, `dbg_pc`, `dbg_instr`, `dbg_reg_sel` y `dbg_reg_val`.
- **Bajo `dut`:** `pc_cur`, `pc_plus4`, `pc_next`, `imm`, `rs1_data`, `rs2_data`, `ru_wr`, `ru_data_src`, `alu_op`, `alu_a_src`, `alu_b_src`, `br_op`, `br_taken`, `dm_wr`, `dm_ctrl`, `alu_res`, `dm_rdata` y `wb_data`.
- **Para ver operandos de ALU:** `alu_in_a` y `alu_in_b`, si se encuentran expuestas en el top-level.

Se prepararon capturas de los nueve componentes y capturas de instrucciones distintas. Para cada evidencia de instrucción, anote el PC, el mnemónico, la palabra hexadecimal, el opcode `[6:0]` y las señales que explican el efecto observado. Los siete casos recomendados son:

1. `ADDI x1,x0,5`, PC `0x00`, palabra `00500093`, opcode `0010011`.
2. `ADD x2,x2,x1`, PC `0x08`, palabra `00110133`, opcode `0110011`.
3. `BNE x1,x0,-8`, PC `0x10`, palabra `FE009CE3`, opcode `1100011`, `br_op=1001` y `br_taken=1` cuando `x1 != 0`.
4. `SW x2,0(x0)`, PC `0x14`, palabra `00202023`, opcode `0100011`, `dm_wr=1` y `dm_ctrl=010`.
5. `LW x3,0(x0)`, PC `0x18`, palabra `00002183`, opcode `0000011`, `ru_data_src=01` y `dm_rdata=0x0000000F`.
6. `LUI x4,0x12345`, PC `0x1C`, palabra `12345237`, opcode `0110111` y `alu_op=1010`.
7. `JAL x13,8`, PC `0x48`, palabra `008006EF`, opcode `1101111`, `br_op=0001` y `ru_data_src=10`.

Guarde las capturas PNG en `capturas/`. Las imágenes utilizadas en el informe deben ser exportaciones reales de GTKWave a partir de `monociclo_tb.vcd`, no diagramas dibujados que sustituyan la simulación.

## 9. Prueba focalizada de una instrucción

`monociclo_instr_tb` ejecuta y verifica la primera instrucción del programa: `ADDI x1,x0,5` (`0x00500093`, opcode `0010011`). Desde `monociclo_vhdl/`:

```cmd
ghdl -e --std=08 monociclo_instr_tb
ghdl -r --std=08 monociclo_instr_tb --assert-level=error --vcd=monociclo_instr_tb.vcd --stop-time=100ns
gtkwave monociclo_instr_tb.vcd
```

En GTKWave se pueden observar `dbg_pc`, `dbg_instr`, `dut.ru_wr`, `dut.ru_data_src`, `dut.alu_op`, `dut.alu_a_src`, `dut.alu_b_src`, `dut.alu_res`, `dut.wb_data` y `dbg_reg_val`. La prueba espera `PC=0` e instrucción `0x00500093` antes del flanco activo; después de ejecutarla, `PC=4` y `x1=5`.


## 11. Flujo rápido de ejecución en Windows CMD

Esta es la secuencia recomendada para ejecutar el proyecto desde la terminal CMD de Visual Studio Code. Sustituya la ruta de ejemplo por la ubicación real de la carpeta del proyecto.

**Paso 1. Abrir CMD en la raíz del proyecto** (la carpeta que contiene `herramientas`, `monociclo_vhdl`, `capturas`, `informe.pdf` y este README):

```cmd
cd /d "C:\ruta\ProyectoFinal_Apellido1_Apellido2"
```

**Paso 2. Regenerar la memoria de instrucciones** si se modificó `programa.s`:

```cmd
python herramientas\asm_rv32i.py herramientas\programa.s monociclo_vhdl\IM\instructions.txt
```

**Paso 3. Entrar a la carpeta VHDL:**

```cmd
cd monociclo_vhdl
```

**Paso 4. Ejecutar los nueve testbenches individuales:**

```cmd
test_modulos.bat
```

**Paso 5. Ejecutar el procesador completo y generar las trazas VCD:**

```cmd
simular.bat
```

El script analiza los fuentes, ejecuta el testbench integral y la prueba focalizada incluida en el proyecto, y genera `monociclo_tb.vcd` y `monociclo_instr_tb.vcd`. También copia la traza integral a la raíz del proyecto para conservarla como evidencia de entrega.

**Paso 6. Abrir la simulación integral en GTKWave:**

```cmd
gtkwave monociclo_tb.vcd
```

**Paso 7. Abrir la prueba focalizada ADDI, si se necesita revisar por separado:**

```cmd
gtkwave monociclo_instr_tb.vcd
```

Para visualizar las señales de una instrucción en particular dentro de la simulación completa, use `dbg_pc` y `dbg_instr` para localizar el ciclo y coloque el marcador de GTKWave en una región estable de ese ciclo. Mantenga `dbg_instr` en hexadecimal para leer la palabra completa; las señales de control como `alu_op`, `br_op`, `dm_ctrl` y `ru_data_src` se pueden cambiar a binario desde **Data Format**.

La secuencia corta de uso habitual, después de generar el programa, es:

```cmd
cd monociclo_vhdl
test_modulos.bat
simular.bat
gtkwave monociclo_tb.vcd
```
