-- PC: contador de programa. Registro de 32 bits con reset sincrono.
library ieee;
use ieee.std_logic_1164.all;

entity PC is
  port (
    clk     : in  std_logic;
    rst     : in  std_logic;                        -- reset sincrono (activo en '1')
    pc_next : in  std_logic_vector(31 downto 0);    -- siguiente valor del PC
    pc_out  : out std_logic_vector(31 downto 0)     -- PC actual
  );
end entity PC;

architecture rtl of PC is
  signal pc_reg : std_logic_vector(31 downto 0) := (others => '0');
begin
  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        pc_reg <= (others => '0');
      else
        pc_reg <= pc_next;
      end if;
    end if;
  end process;

  pc_out <= pc_reg;
end architecture rtl;
