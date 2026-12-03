-- DM: memoria de datos byte-direccionable (1 KiB, little-endian).
-- ctrl = funct3: loads 000 LB, 001 LH, 010 LW, 100 LBU, 101 LHU; stores 000 SB, 001 SH, 010 SW.
-- Escritura sincrona (flanco de subida), lectura combinacional.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity DM is
  port (
    clk   : in  std_logic;
    we    : in  std_logic;                          -- DMWr
    ctrl  : in  std_logic_vector(2 downto 0);       -- DMCtrl
    addr  : in  std_logic_vector(31 downto 0);
    wdata : in  std_logic_vector(31 downto 0);
    rdata : out std_logic_vector(31 downto 0)
  );
end entity DM;

architecture rtl of DM is
  type mem_t is array (0 to 1023) of std_logic_vector(7 downto 0);
  signal mem : mem_t := (others => (others => '0'));
  signal i0, i1, i2, i3 : natural range 0 to 1023 := 0;
begin
  i0 <= to_integer(unsigned(addr(9 downto 0)));
  i1 <= (i0 + 1) mod 1024;
  i2 <= (i0 + 2) mod 1024;
  i3 <= (i0 + 3) mod 1024;

  -- escritura
  process (clk)
  begin
    if rising_edge(clk) then
      if we = '1' then
        mem(i0) <= wdata(7 downto 0);                          -- SB, SH, SW
        if ctrl(1 downto 0) /= "00" then
          mem(i1) <= wdata(15 downto 8);                       -- SH, SW
        end if;
        if ctrl(1) = '1' then
          mem(i2) <= wdata(23 downto 16);                      -- SW
          mem(i3) <= wdata(31 downto 24);
        end if;
      end if;
    end if;
  end process;

  -- lectura con extension de signo / cero
  process (mem, ctrl, i0, i1, i2, i3)
    variable v : std_logic_vector(31 downto 0);
  begin
    v := (others => '0');
    case ctrl is
      when "000" =>                                            -- LB
        v(7 downto 0)  := mem(i0);
        v(31 downto 8) := (others => mem(i0)(7));
      when "001" =>                                            -- LH
        v(15 downto 0)  := mem(i1) & mem(i0);
        v(31 downto 16) := (others => mem(i1)(7));
      when "010" =>                                            -- LW
        v := mem(i3) & mem(i2) & mem(i1) & mem(i0);
      when "100" =>                                            -- LBU
        v(7 downto 0) := mem(i0);
      when "101" =>                                            -- LHU
        v(15 downto 0) := mem(i1) & mem(i0);
      when others => null;
    end case;
    rdata <= v;
  end process;
end architecture rtl;
