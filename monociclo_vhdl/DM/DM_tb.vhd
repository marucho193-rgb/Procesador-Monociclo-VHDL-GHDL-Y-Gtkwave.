library ieee;
use ieee.std_logic_1164.all;

entity DM_tb is
end entity DM_tb;

architecture sim of DM_tb is
  signal clk, we : std_logic := '0';
  signal ctrl    : std_logic_vector(2 downto 0) := "010";
  signal addr, wdata, rdata : std_logic_vector(31 downto 0) := (others => '0');
  signal done    : boolean := false;
begin
  dut : entity work.DM port map (clk => clk, we => we, ctrl => ctrl, addr => addr,
                                 wdata => wdata, rdata => rdata);

  process begin
    while not done loop
      clk <= '0'; wait for 5 ns; clk <= '1'; wait for 5 ns;
    end loop;
    wait;
  end process;

  process
    procedure wr(c : std_logic_vector(2 downto 0); a, d : std_logic_vector(31 downto 0)) is
    begin
      wait until falling_edge(clk);
      we <= '1'; ctrl <= c; addr <= a; wdata <= d;
      wait until falling_edge(clk);
      we <= '0';
    end procedure;
    procedure rdchk(c : std_logic_vector(2 downto 0); a, e : std_logic_vector(31 downto 0); n : string) is
    begin
      ctrl <= c; addr <= a; wait for 1 ns;
      assert rdata = e report "DM " & n & ": obtenido 0x" & to_hstring(rdata) & ", esperado 0x" & to_hstring(e) severity error;
    end procedure;
  begin
    wr("010", x"00000000", x"AABBCCDD");                       -- SW
    rdchk("010", x"00000000", x"AABBCCDD", "LW");
    rdchk("000", x"00000000", x"FFFFFFDD", "LB (signo)");
    rdchk("100", x"00000000", x"000000DD", "LBU");
    rdchk("000", x"00000003", x"FFFFFFAA", "LB byte 3");
    rdchk("001", x"00000000", x"FFFFCCDD", "LH (signo)");
    rdchk("101", x"00000000", x"0000CCDD", "LHU");
    rdchk("101", x"00000002", x"0000AABB", "LHU alto");
    wr("000", x"00000004", x"00000011");                       -- SB
    rdchk("010", x"00000004", x"00000011", "SB no toca vecinos");
    wr("001", x"00000008", x"00001234");                       -- SH
    rdchk("010", x"00000008", x"00001234", "SH");
    report "DM_tb: fin" severity note;
    done <= true; wait;
  end process;
end architecture sim;
