-- RU: banco de 32 registros de 32 bits. x0 siempre vale cero.
-- Lectura combinacional (2 puertos + 1 puerto de depuracion), escritura en flanco de subida.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity RU is
  port (
    clk     : in  std_logic;
    we      : in  std_logic;                        -- RUWr
    rs1     : in  std_logic_vector(4 downto 0);
    rs2     : in  std_logic_vector(4 downto 0);
    rd      : in  std_logic_vector(4 downto 0);
    wdata   : in  std_logic_vector(31 downto 0);
    rd1     : out std_logic_vector(31 downto 0);
    rd2     : out std_logic_vector(31 downto 0);
    dbg_sel : in  std_logic_vector(4 downto 0);     -- puerto de depuracion
    dbg_val : out std_logic_vector(31 downto 0)
  );
end entity RU;

architecture rtl of RU is
  type reg_array is array (0 to 31) of std_logic_vector(31 downto 0);
  signal regs : reg_array := (others => (others => '0'));
begin
  process (clk)
  begin
    if rising_edge(clk) then
      if we = '1' and rd /= "00000" then
        regs(to_integer(unsigned(rd))) <= wdata;
      end if;
    end if;
  end process;

  rd1     <= (others => '0') when rs1 = "00000"    else regs(to_integer(unsigned(rs1)));
  rd2     <= (others => '0') when rs2 = "00000"    else regs(to_integer(unsigned(rs2)));
  dbg_val <= (others => '0') when dbg_sel = "00000" else regs(to_integer(unsigned(dbg_sel)));
end architecture rtl;
