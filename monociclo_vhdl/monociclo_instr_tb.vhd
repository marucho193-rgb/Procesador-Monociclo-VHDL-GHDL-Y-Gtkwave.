-- Prueba focalizada de una instruccion del programa: ADDI x1,x0,5.
-- Se usa el mismo top-level y la misma IM/instructions.txt que en monociclo_tb.
-- La traza permite observar el opcode y las senales de control de un ciclo concreto.
library ieee;
use ieee.std_logic_1164.all;
use std.env.all;

entity monociclo_instr_tb is end entity monociclo_instr_tb;

architecture sim of monociclo_instr_tb is
  constant T_CLK : time := 10 ns;
  signal clk, rst : std_logic := '0';
  signal dbg_pc, dbg_instr, dbg_reg_val : std_logic_vector(31 downto 0);
  signal dbg_reg_sel : std_logic_vector(4 downto 0) := "00001";
  signal done : boolean := false;
begin
  dut : entity work.monociclo
    port map (clk => clk, rst => rst, dbg_pc => dbg_pc, dbg_instr => dbg_instr,
              dbg_reg_sel => dbg_reg_sel, dbg_reg_val => dbg_reg_val);

  clock_gen : process
  begin
    while not done loop
      clk <= '0'; wait for T_CLK / 2;
      clk <= '1'; wait for T_CLK / 2;
    end loop;
    wait;
  end process;

  stimulus : process
  begin
    rst <= '1';
    wait for 2 * T_CLK;
    wait until falling_edge(clk);
    rst <= '0';
    wait for 1 ns;

    assert dbg_pc = x"00000000"
      report "monociclo_instr_tb: el PC inicial debe ser 0" severity error;
    assert dbg_instr = x"00500093"
      report "monociclo_instr_tb: se esperaba ADDI x1,x0,5 (0x00500093) en IM[0]" severity error;

    wait until rising_edge(clk);
    wait for 1 ns;
    assert dbg_pc = x"00000004"
      report "monociclo_instr_tb: PC debe avanzar a 4 tras ADDI" severity error;
    assert dbg_reg_val = x"00000005"
      report "monociclo_instr_tb: x1 debe quedar en 5 tras ADDI" severity error;

    report "monociclo_instr_tb: ADDI x1,x0,5 ejecutada correctamente" severity note;
    done <= true;
    finish;
    wait;
  end process;
end architecture sim;
