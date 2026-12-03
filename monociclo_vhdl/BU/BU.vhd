-- BU: unidad de saltos. Evalua la condicion del branch (BEQ..BGEU) y JAL.
-- br_op: 0000 sin salto | 0001 salto incondicional (JAL) | 1fff branch con funct3 = fff
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity BU is
  port (
    rs1_data : in  std_logic_vector(31 downto 0);
    rs2_data : in  std_logic_vector(31 downto 0);
    br_op    : in  std_logic_vector(3 downto 0);    -- BrOp
    taken    : out std_logic                        -- NextPCSrc
  );
end entity BU;

architecture rtl of BU is
begin
  process (rs1_data, rs2_data, br_op)
    variable eq  : boolean;
    variable lt  : boolean;
    variable ltu : boolean;
  begin
    eq  := (rs1_data = rs2_data);
    lt  := (signed(rs1_data) < signed(rs2_data));
    ltu := (unsigned(rs1_data) < unsigned(rs2_data));
    taken <= '0';
    if br_op = "0001" then
      taken <= '1';
    elsif br_op(3) = '1' then
      case br_op(2 downto 0) is
        when "000" => if eq      then taken <= '1'; end if;   -- BEQ
        when "001" => if not eq  then taken <= '1'; end if;   -- BNE
        when "100" => if lt      then taken <= '1'; end if;   -- BLT
        when "101" => if not lt  then taken <= '1'; end if;   -- BGE
        when "110" => if ltu     then taken <= '1'; end if;   -- BLTU
        when "111" => if not ltu then taken <= '1'; end if;   -- BGEU
        when others => null;
      end case;
    end if;
  end process;
end architecture rtl;
