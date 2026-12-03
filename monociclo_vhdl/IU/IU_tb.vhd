library ieee;
use ieee.std_logic_1164.all;

entity IU_tb is
end entity IU_tb;

architecture sim of IU_tb is
  signal instr, imm : std_logic_vector(31 downto 0) := (others => '0');
begin
  dut : entity work.IU port map (instr => instr, imm => imm);

  process begin
    instr <= x"FFF08093"; wait for 1 ns;   -- addi x1,x1,-1  (I)
    assert imm = x"FFFFFFFF" report "IU: tipo I (-1)" severity error;
    instr <= x"00500093"; wait for 1 ns;   -- addi x1,x0,5
    assert imm = x"00000005" report "IU: tipo I (5)" severity error;
    instr <= x"00702623"; wait for 1 ns;   -- sw x7,12(x0)  (S)
    assert imm = x"0000000C" report "IU: tipo S (12)" severity error;
    instr <= x"FE009CE3"; wait for 1 ns;   -- bne x1,x0,-8  (B)
    assert imm = x"FFFFFFF8" report "IU: tipo B (-8)" severity error;
    instr <= x"0034C463"; wait for 1 ns;   -- blt x9,x3,8   (B)
    assert imm = x"00000008" report "IU: tipo B (8)" severity error;
    instr <= x"12345237"; wait for 1 ns;   -- lui x4,0x12345 (U)
    assert imm = x"12345000" report "IU: tipo U" severity error;
    instr <= x"008006EF"; wait for 1 ns;   -- jal x13,8     (J)
    assert imm = x"00000008" report "IU: tipo J (8)" severity error;
    instr <= x"FFDFF06F"; wait for 1 ns;   -- jal x0,-4     (J)
    assert imm = x"FFFFFFFC" report "IU: tipo J (-4)" severity error;
    report "IU_tb: fin" severity note;
    wait;
  end process;
end architecture sim;
