-- monociclo: top-level del procesador RISC-V RV32I monociclo.
-- Instancia y cablea PC, MuxPC, IM, CU, RU, IU, ALU, BU y DM.
-- Flujo: PC -> IM -> CU/RU/IU -> ALU (+BU) -> DM -> mux write-back -> RU, MuxPC -> PC.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity monociclo is
  port (
    clk         : in  std_logic;
    rst         : in  std_logic;
    dbg_pc      : out std_logic_vector(31 downto 0);
    dbg_instr   : out std_logic_vector(31 downto 0);
    dbg_reg_sel : in  std_logic_vector(4 downto 0);    -- registro a inspeccionar
    dbg_reg_val : out std_logic_vector(31 downto 0)    -- su valor
  );
end entity monociclo;

architecture rtl of monociclo is
  -- Fetch
  signal pc_cur, pc_plus4, pc_next : std_logic_vector(31 downto 0);
  signal instr                     : std_logic_vector(31 downto 0);
  -- Decode
  signal imm, rs1_data, rs2_data   : std_logic_vector(31 downto 0);
  -- Senales de control
  signal ru_wr, alu_a_src, alu_b_src, dm_wr, br_taken : std_logic;
  signal ru_data_src               : std_logic_vector(1 downto 0);
  signal alu_op, br_op             : std_logic_vector(3 downto 0);
  signal dm_ctrl                   : std_logic_vector(2 downto 0);
  -- Execute / Memory / Write-back
  signal ru_we, dm_we              : std_logic;   -- escrituras bloqueadas durante reset
  signal alu_in_a, alu_in_b, alu_res, dm_rdata, wb_data : std_logic_vector(31 downto 0);
begin
  pc_plus4 <= std_logic_vector(unsigned(pc_cur) + 4);
  ru_we    <= ru_wr and not rst;
  dm_we    <= dm_wr and not rst;

  u_pc : entity work.PC
    port map (clk => clk, rst => rst, pc_next => pc_next, pc_out => pc_cur);

  u_muxpc : entity work.MuxPC
    port map (sel => br_taken, pc_plus4 => pc_plus4, target => alu_res, pc_next => pc_next);

  u_im : entity work.IM
    port map (addr => pc_cur, instr => instr);

  u_cu : entity work.CU
    port map (opcode => instr(6 downto 0), funct3 => instr(14 downto 12), funct7 => instr(31 downto 25),
              ru_wr => ru_wr, ru_data_src => ru_data_src, alu_op => alu_op,
              alu_a_src => alu_a_src, alu_b_src => alu_b_src, br_op => br_op,
              dm_wr => dm_wr, dm_ctrl => dm_ctrl);

  u_ru : entity work.RU
    port map (clk => clk, we => ru_we, rs1 => instr(19 downto 15), rs2 => instr(24 downto 20),
              rd => instr(11 downto 7), wdata => wb_data, rd1 => rs1_data, rd2 => rs2_data,
              dbg_sel => dbg_reg_sel, dbg_val => dbg_reg_val);

  u_iu : entity work.IU
    port map (instr => instr, imm => imm);

  -- Mux de operandos de la ALU
  alu_in_a <= pc_cur  when alu_a_src = '1' else rs1_data;
  alu_in_b <= imm     when alu_b_src = '1' else rs2_data;

  u_alu : entity work.ALU
    port map (a => alu_in_a, b => alu_in_b, op => alu_op, result => alu_res);

  u_bu : entity work.BU
    port map (rs1_data => rs1_data, rs2_data => rs2_data, br_op => br_op, taken => br_taken);

  u_dm : entity work.DM
    port map (clk => clk, we => dm_we, ctrl => dm_ctrl, addr => alu_res,
              wdata => rs2_data, rdata => dm_rdata);

  -- Mux write-back
  with ru_data_src select
    wb_data <= alu_res  when "00",
               dm_rdata when "01",
               pc_plus4 when others;

  dbg_pc    <= pc_cur;
  dbg_instr <= instr;
end architecture rtl;
