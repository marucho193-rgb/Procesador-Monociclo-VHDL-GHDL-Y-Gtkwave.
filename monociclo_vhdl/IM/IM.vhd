-- IM: memoria de instrucciones (ROM) cargada con textio desde instructions.txt.
-- Formato del archivo: un byte en binario por linea, 4 lineas por instruccion,
-- primer byte = MSB de la palabra. Lineas que no sean 8 bits (comentarios) se ignoran.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity IM is
  generic (
    FILE_NAME : string := "IM/instructions.txt"    -- ruta relativa a monociclo_vhdl/
  );
  port (
    addr  : in  std_logic_vector(31 downto 0);     -- direccion en bytes (PC)
    instr : out std_logic_vector(31 downto 0)
  );
end entity IM;

architecture rtl of IM is
  constant MEM_BYTES : natural := 1024;
  type byte_array is array (0 to MEM_BYTES - 1) of std_logic_vector(7 downto 0);

  impure function load_mem(fname : string) return byte_array is
    file     f      : text;
    variable status : file_open_status;
    variable l      : line;
    variable m      : byte_array := (others => (others => '0'));
    variable i      : natural := 0;
    variable b      : bit_vector(7 downto 0);
    variable good   : boolean;
  begin
    file_open(status, f, fname, read_mode);
    assert status = open_ok
      report "IM: no se pudo abrir " & fname & " (ejecute desde monociclo_vhdl/)"
      severity failure;
    while not endfile(f) and i < MEM_BYTES loop
      readline(f, l);
      read(l, b, good);
      if good then
        m(i) := to_stdlogicvector(b);
        i := i + 1;
      end if;
    end loop;
    file_close(f);
    return m;
  end function load_mem;

  constant mem : byte_array := load_mem(FILE_NAME);
  signal idx   : natural range 0 to MEM_BYTES - 4 := 0;
begin
  -- addr(9:2)*4: palabra alineada dentro de 1 KiB
  idx   <= to_integer(unsigned(addr(9 downto 2))) * 4;
  instr <= mem(idx) & mem(idx + 1) & mem(idx + 2) & mem(idx + 3);
end architecture rtl;
