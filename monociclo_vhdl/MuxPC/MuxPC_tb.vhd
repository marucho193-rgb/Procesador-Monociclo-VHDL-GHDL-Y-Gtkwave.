library ieee;
use ieee.std_logic_1164.all;

entity MuxPC_tb is
end entity MuxPC_tb;

architecture sim of MuxPC_tb is
  signal sel : std_logic := '0';
  signal p4  : std_logic_vector(31 downto 0) := x"00000004";
  signal tg  : std_logic_vector(31 downto 0) := x"00000040";
  signal nx  : std_logic_vector(31 downto 0);
begin
  dut : entity work.MuxPC port map (sel => sel, pc_plus4 => p4, target => tg, pc_next => nx);

  process begin
    wait for 1 ns;
    assert nx = x"00000004" report "MuxPC: sel=0 debe dar PC+4" severity error;
    sel <= '1'; wait for 1 ns;
    assert nx = x"00000040" report "MuxPC: sel=1 debe dar destino" severity error;
    report "MuxPC_tb: fin" severity note;
    wait;
  end process;
end architecture sim;
