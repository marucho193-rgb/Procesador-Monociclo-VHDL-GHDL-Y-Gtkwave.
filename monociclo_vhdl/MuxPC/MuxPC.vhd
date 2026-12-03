-- MuxPC: elige el siguiente PC entre PC+4 y el destino de salto.
library ieee;
use ieee.std_logic_1164.all;

entity MuxPC is
  port (
    sel      : in  std_logic;                       -- NextPCSrc: '1' = salto tomado
    pc_plus4 : in  std_logic_vector(31 downto 0);
    target   : in  std_logic_vector(31 downto 0);   -- destino de salto (sale de la ALU)
    pc_next  : out std_logic_vector(31 downto 0)
  );
end entity MuxPC;

architecture rtl of MuxPC is
begin
  pc_next <= target when sel = '1' else pc_plus4;
end architecture rtl;
