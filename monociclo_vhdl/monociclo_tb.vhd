-- Testbench del procesador completo. Ejecuta el programa de IM/instructions.txt,
-- genera el VCD (ghdl -r ... --vcd=monociclo_tb.vcd) y verifica el estado final
-- de los registros contra el modelo de referencia (herramientas/asm_rv32i.py).
library ieee;
use ieee.std_logic_1164.all;
use work.tb_helpers_pkg.all;

entity monociclo_tb is
end entity monociclo_tb;

architecture sim of monociclo_tb is
  constant T_CLK : time := 10 ns;
  signal clk, rst      : std_logic := '0';
  signal dbg_pc, dbg_instr, dbg_reg_val : std_logic_vector(31 downto 0);
  signal dbg_reg_sel   : std_logic_vector(4 downto 0) := (others => '0');
  signal done          : boolean := false;
begin
  dut : entity work.monociclo
    port map (clk => clk, rst => rst, dbg_pc => dbg_pc, dbg_instr => dbg_instr,
              dbg_reg_sel => dbg_reg_sel, dbg_reg_val => dbg_reg_val);

  clk_gen : process
  begin
    while not done loop
      clk <= '0'; wait for T_CLK / 2;
      clk <= '1'; wait for T_CLK / 2;
    end loop;
    wait;
  end process;

  stim : process
    procedure sel(s : in std_logic_vector(4 downto 0)) is
    begin
      dbg_reg_sel <= s;
      wait for 1 ns;
    end procedure;
  begin
    rst <= '1';
    wait for 2 * T_CLK;
    wait until falling_edge(clk);
    rst <= '0';

    -- el programa ejecuta 49 instrucciones hasta el bucle final (jal x0,0)
    for i in 1 to 55 loop
      wait until rising_edge(clk);
    end loop;
    wait for 1 ns;

    report "PC final = 0x" & to_hstring(dbg_pc) & " (esperado 0x000000A8)" severity note;
    assert dbg_pc = x"000000A8" report "El PC no llego al bucle final" severity error;

    sel("00001"); check_reg("x1", dbg_reg_val, x"00000000");
    sel("00010"); check_reg("x2", dbg_reg_val, x"0000000F");
    sel("00011"); check_reg("x3", dbg_reg_val, x"0000000F");
    sel("00100"); check_reg("x4", dbg_reg_val, x"12345000");
    sel("00101"); check_reg("x5", dbg_reg_val, x"1234500F");
    sel("00110"); check_reg("x6", dbg_reg_val, x"000000F0");
    sel("00111"); check_reg("x7", dbg_reg_val, x"000000E1");
    sel("01000"); check_reg("x8", dbg_reg_val, x"FFFFFFFF");
    sel("01001"); check_reg("x9", dbg_reg_val, x"FFFFFFFF");
    sel("01010"); check_reg("x10", dbg_reg_val, x"000000FF");
    sel("01011"); check_reg("x11", dbg_reg_val, x"00000001");
    sel("01100"); check_reg("x12", dbg_reg_val, x"00000000");
    sel("01101"); check_reg("x13", dbg_reg_val, x"0000004C");
    sel("01110"); check_reg("x14", dbg_reg_val, x"00000000");
    sel("01111"); check_reg("x15", dbg_reg_val, x"FFFFFFFF");
    sel("10000"); check_reg("x16", dbg_reg_val, x"000000E1");
    sel("10001"); check_reg("x17", dbg_reg_val, x"00000001");
    sel("10010"); check_reg("x18", dbg_reg_val, x"000000F1");
    sel("10011"); check_reg("x19", dbg_reg_val, x"00000001");
    sel("10100"); check_reg("x20", dbg_reg_val, x"00000078");
    sel("10101"); check_reg("x21", dbg_reg_val, x"000000FF");
    sel("10110"); check_reg("x22", dbg_reg_val, x"000000AA");
    sel("10111"); check_reg("x23", dbg_reg_val, x"00000001");
    sel("11000"); check_reg("x24", dbg_reg_val, x"00000000");
    sel("11001"); check_reg("x25", dbg_reg_val, x"FFFFFFFF");
    sel("11010"); check_reg("x26", dbg_reg_val, x"0000001E");
    sel("11011"); check_reg("x27", dbg_reg_val, x"0000003C");
    sel("11100"); check_reg("x28", dbg_reg_val, x"00000000");
    sel("11101"); check_reg("x29", dbg_reg_val, x"00000000");
    sel("11110"); check_reg("x30", dbg_reg_val, x"00000000");
    sel("11111"); check_reg("x31", dbg_reg_val, x"00000000");
    sel("01100"); check_reg("x12 (debe seguir en 0: saltos tomados)", dbg_reg_val, x"00000000");

    report "monociclo_tb: verificacion terminada" severity note;
    done <= true;
    wait;
  end process;
end architecture sim;
