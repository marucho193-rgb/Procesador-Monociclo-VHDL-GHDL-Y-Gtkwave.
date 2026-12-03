-- Paquete de ayuda para el testbench del procesador completo.
library ieee;
use ieee.std_logic_1164.all;

package tb_helpers_pkg is
  procedure check_reg(name : in string; got : in std_logic_vector(31 downto 0);
                      expected : in std_logic_vector(31 downto 0));
end package tb_helpers_pkg;

package body tb_helpers_pkg is
  procedure check_reg(name : in string; got : in std_logic_vector(31 downto 0);
                      expected : in std_logic_vector(31 downto 0)) is
  begin
    assert got = expected
      report name & ": obtenido 0x" & to_hstring(got) & ", esperado 0x" & to_hstring(expected)
      severity error;
    if got = expected then
      report name & " = 0x" & to_hstring(got) & "  OK" severity note;
    end if;
  end procedure check_reg;
end package body tb_helpers_pkg;
