library ieee;
use ieee.std_logic_1164.all;

entity BU_tb is
end entity BU_tb;

architecture sim of BU_tb is
  signal a, b : std_logic_vector(31 downto 0) := (others => '0');
  signal op   : std_logic_vector(3 downto 0) := (others => '0');
  signal tk   : std_logic;
begin
  dut : entity work.BU port map (rs1_data => a, rs2_data => b, br_op => op, taken => tk);

  process
    procedure t(o : std_logic_vector(3 downto 0); x, y : std_logic_vector(31 downto 0);
                e : std_logic; n : string) is
    begin
      op <= o; a <= x; b <= y; wait for 1 ns;
      assert tk = e report "BU " & n severity error;
    end procedure;
  begin
    t("0000", x"00000001", x"00000001", '0', "sin salto");
    t("0001", x"00000001", x"00000002", '1', "JAL siempre salta");
    t("1000", x"00000005", x"00000005", '1', "BEQ igual");
    t("1000", x"00000005", x"00000006", '0', "BEQ distinto");
    t("1001", x"00000005", x"00000006", '1', "BNE distinto");
    t("1001", x"00000005", x"00000005", '0', "BNE igual");
    t("1100", x"FFFFFFFF", x"00000001", '1', "BLT con signo (-1<1)");
    t("1100", x"00000001", x"FFFFFFFF", '0', "BLT con signo (1<-1)");
    t("1101", x"00000001", x"FFFFFFFF", '1', "BGE con signo (1>=-1)");
    t("1101", x"FFFFFFFF", x"00000001", '0', "BGE con signo (-1>=1)");
    t("1110", x"00000001", x"FFFFFFFF", '1', "BLTU sin signo");
    t("1110", x"FFFFFFFF", x"00000001", '0', "BLTU sin signo 2");
    t("1111", x"FFFFFFFF", x"00000001", '1', "BGEU sin signo");
    t("1111", x"00000001", x"FFFFFFFF", '0', "BGEU sin signo 2");
    report "BU_tb: fin" severity note;
    wait;
  end process;
end architecture sim;
