-- Se ejecuta desde la carpeta IM/ (lee ./instructions.txt).
library ieee;
use ieee.std_logic_1164.all;

entity IM_tb is
end entity IM_tb;

architecture sim of IM_tb is
  signal addr  : std_logic_vector(31 downto 0) := (others => '0');
  signal instr : std_logic_vector(31 downto 0);
begin
  dut : entity work.IM generic map (FILE_NAME => "instructions.txt")
                       port map (addr => addr, instr => instr);

  process begin
    wait for 1 ns;
    assert instr = x"00500093" report "IM: palabra 0 debe ser 0x00500093 (addi x1,x0,5)" severity error;
    addr <= x"00000004"; wait for 1 ns;
    assert instr = x"00000113" report "IM: palabra 1 debe ser 0x00000113 (addi x2,x0,0)" severity error;
    addr <= x"00000010"; wait for 1 ns;
    assert instr = x"FE009CE3" report "IM: palabra 4 debe ser 0xFE009CE3 (bne x1,x0,-8)" severity error;
    report "IM_tb: fin" severity note;
    wait;
  end process;
end architecture sim;
