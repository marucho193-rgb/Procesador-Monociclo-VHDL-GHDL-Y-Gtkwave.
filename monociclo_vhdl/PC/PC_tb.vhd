library ieee;
use ieee.std_logic_1164.all;

entity PC_tb is
end entity PC_tb;

architecture sim of PC_tb is
  signal clk  : std_logic := '0';
  signal rst  : std_logic := '1';
  signal nxt  : std_logic_vector(31 downto 0) := x"00000010";
  signal outp : std_logic_vector(31 downto 0);
  signal done : boolean := false;
begin
  dut : entity work.PC port map (clk => clk, rst => rst, pc_next => nxt, pc_out => outp);

  process begin
    while not done loop
      clk <= '0'; wait for 5 ns; clk <= '1'; wait for 5 ns;
    end loop;
    wait;
  end process;

  process begin
    wait until rising_edge(clk); wait for 1 ns;
    assert outp = x"00000000" report "PC: el reset debe dejar 0" severity error;
    rst <= '0';
    wait until rising_edge(clk); wait for 1 ns;
    assert outp = x"00000010" report "PC: debe cargar pc_next" severity error;
    nxt <= x"00000014";
    wait until rising_edge(clk); wait for 1 ns;
    assert outp = x"00000014" report "PC: debe cargar 0x14" severity error;
    rst <= '1';
    wait until rising_edge(clk); wait for 1 ns;
    assert outp = x"00000000" report "PC: reset sincrono" severity error;
    report "PC_tb: fin" severity note;
    done <= true; wait;
  end process;
end architecture sim;
