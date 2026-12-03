library ieee;
use ieee.std_logic_1164.all;

entity RU_tb is
end entity RU_tb;

architecture sim of RU_tb is
  signal clk, we : std_logic := '0';
  signal rs1, rs2, rd, dsel : std_logic_vector(4 downto 0) := (others => '0');
  signal wdata, rd1, rd2, dval : std_logic_vector(31 downto 0) := (others => '0');
  signal done : boolean := false;
begin
  dut : entity work.RU port map (clk => clk, we => we, rs1 => rs1, rs2 => rs2, rd => rd,
                                 wdata => wdata, rd1 => rd1, rd2 => rd2,
                                 dbg_sel => dsel, dbg_val => dval);

  process begin
    while not done loop
      clk <= '0'; wait for 5 ns; clk <= '1'; wait for 5 ns;
    end loop;
    wait;
  end process;

  process begin
    wait until falling_edge(clk);
    -- escribir x5 = 0xDEADBEEF y x6 = 0x12345678
    we <= '1'; rd <= "00101"; wdata <= x"DEADBEEF";
    wait until falling_edge(clk);
    rd <= "00110"; wdata <= x"12345678";
    wait until falling_edge(clk);
    -- intento de escribir en x0 (debe ignorarse)
    rd <= "00000"; wdata <= x"FFFFFFFF";
    wait until falling_edge(clk);
    we <= '0';
    rs1 <= "00101"; rs2 <= "00110"; dsel <= "00110"; wait for 1 ns;
    assert rd1 = x"DEADBEEF" report "RU: x5 mal leido" severity error;
    assert rd2 = x"12345678" report "RU: x6 mal leido" severity error;
    assert dval = x"12345678" report "RU: puerto debug mal" severity error;
    rs1 <= "00000"; rs2 <= "00000"; wait for 1 ns;
    assert rd1 = x"00000000" and rd2 = x"00000000" report "RU: x0 debe ser siempre 0" severity error;
    -- sin we no se escribe
    rd <= "00111"; wdata <= x"0000AAAA"; rs1 <= "00111"; wait until falling_edge(clk); wait for 1 ns;
    assert rd1 = x"00000000" report "RU: escribio con we=0" severity error;
    report "RU_tb: fin" severity note;
    done <= true; wait;
  end process;
end architecture sim;
