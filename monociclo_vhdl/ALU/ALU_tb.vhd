library ieee;
use ieee.std_logic_1164.all;

entity ALU_tb is end entity ALU_tb;

architecture sim of ALU_tb is
  signal a, b, r : std_logic_vector(31 downto 0) := (others => '0');
  signal op      : std_logic_vector(3 downto 0) := (others => '0');
begin
  dut : entity work.ALU port map (a => a, b => b, op => op, result => r);

  process
    procedure t(o : std_logic_vector(3 downto 0); x, y, e : std_logic_vector(31 downto 0); n : string) is
    begin
      op <= o; a <= x; b <= y; wait for 1 ns;
      assert r = e report "ALU " & n & ": obtenido 0x" & to_hstring(r) & ", esperado 0x" & to_hstring(e) severity error;
    end procedure;
  begin
    t("0000", x"0000000A", x"00000003", x"0000000D", "ADD");
    t("0000", x"FFFFFFFF", x"00000001", x"00000000", "ADD modulo 2^32");
    t("1000", x"0000000A", x"00000003", x"00000007", "SUB");
    t("1000", x"00000003", x"0000000A", x"FFFFFFF9", "SUB negativo");
    t("0111", x"0000000A", x"00000003", x"00000002", "AND");
    t("0110", x"0000000A", x"00000003", x"0000000B", "OR");
    t("0100", x"0000000A", x"00000003", x"00000009", "XOR");
    t("0001", x"0000000A", x"00000003", x"00000050", "SLL");
    t("0101", x"80000000", x"00000004", x"08000000", "SRL");
    t("1101", x"80000000", x"00000004", x"F8000000", "SRA");
    t("0010", x"FFFFFFFF", x"00000001", x"00000001", "SLT (-1 < 1)");
    t("0010", x"00000001", x"FFFFFFFF", x"00000000", "SLT (1 < -1)");
    t("0011", x"FFFFFFFF", x"00000001", x"00000000", "SLTU");
    t("0011", x"00000001", x"FFFFFFFF", x"00000001", "SLTU inverso");
    t("1010", x"12345678", x"ABCDE000", x"ABCDE000", "PASS_B (LUI)");
    report "ALU_tb: todas las pruebas terminaron" severity note;
    wait;
  end process;
end architecture sim;
