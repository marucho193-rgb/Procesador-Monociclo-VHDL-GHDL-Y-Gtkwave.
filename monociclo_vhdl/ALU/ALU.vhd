-- ALU RV32I. La codificacion ALUOp sigue la Tabla 3.5 del libro
-- "Arquitectura de Computadoras con RISC-V" (UTP, 2022).
-- 0000 ADD | 1000 SUB | 0001 SLL | 0101 SRL | 1101 SRA
-- 0010 SLT | 0011 SLTU | 0100 XOR | 0110 OR | 0111 AND
-- 1010 PASS_B se reserva como extension para implementar LUI.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ALU is
  port (
    a      : in  std_logic_vector(31 downto 0);
    b      : in  std_logic_vector(31 downto 0);
    op     : in  std_logic_vector(3 downto 0); -- ALUOp
    result : out std_logic_vector(31 downto 0)
  );
end entity ALU;

architecture rtl of ALU is
begin
  process (a, b, op)
    variable sh : natural range 0 to 31;
  begin
    sh := to_integer(unsigned(b(4 downto 0)));
    case op is
      when "0000" => result <= std_logic_vector(unsigned(a) + unsigned(b));
      when "1000" => result <= std_logic_vector(unsigned(a) - unsigned(b));
      when "0001" => result <= std_logic_vector(shift_left(unsigned(a), sh));
      when "0101" => result <= std_logic_vector(shift_right(unsigned(a), sh));
      when "1101" => result <= std_logic_vector(shift_right(signed(a), sh));
      when "0010" =>
        if signed(a) < signed(b) then result <= x"00000001"; else result <= x"00000000"; end if;
      when "0011" =>
        if unsigned(a) < unsigned(b) then result <= x"00000001"; else result <= x"00000000"; end if;
      when "0100" => result <= a xor b;
      when "0110" => result <= a or b;
      when "0111" => result <= a and b;
      when "1010" => result <= b; -- PASS_B, usado por LUI
      when others => result <= (others => '0');
    end case;
  end process;
end architecture rtl;
