-- IU: extensor de inmediatos para formatos I, S, B, U y J (decodifica por opcode).
library ieee;
use ieee.std_logic_1164.all;

entity IU is
  port (
    instr : in  std_logic_vector(31 downto 0);
    imm   : out std_logic_vector(31 downto 0)
  );
end entity IU;

architecture rtl of IU is
  signal sgn : std_logic_vector(31 downto 0);   -- bit de signo replicado
begin
  sgn <= (others => instr(31));

  process (instr, sgn)
  begin
    case instr(6 downto 0) is
      when "0010011" | "0000011" | "1100111" =>   -- I (OP-IMM, LOAD, JALR)
        imm <= sgn(31 downto 12) & instr(31 downto 20);
      when "0100011" =>                           -- S (stores)
        imm <= sgn(31 downto 12) & instr(31 downto 25) & instr(11 downto 7);
      when "1100011" =>                           -- B (branches)
        imm <= sgn(31 downto 13) & instr(31) & instr(7) & instr(30 downto 25) & instr(11 downto 8) & '0';
      when "0110111" | "0010111" =>               -- U (LUI, AUIPC)
        imm <= instr(31 downto 12) & x"000";
      when "1101111" =>                           -- J (JAL)
        imm <= sgn(31 downto 21) & instr(31) & instr(19 downto 12) & instr(20) & instr(30 downto 21) & '0';
      when others =>
        imm <= (others => '0');
    end case;
  end process;
end architecture rtl;
