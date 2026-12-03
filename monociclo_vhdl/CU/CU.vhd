-- CU: decodifica opcode/funct3/funct7 y genera las senales de control.
-- RUDataSrc: 00 = ALU, 01 = DM (loads), 10 = PC+4 (JAL).
-- ALUASrc: 0 = rs1, 1 = PC. ALUBSrc: 0 = rs2, 1 = inmediato.
-- BrOp conserva el puerto de 4 bits de la clase:
--   0000 = sin salto, 0001 = JAL, 1fff = branch identificado por funct3.
-- La codificacion ALUOp corresponde a la Tabla 3.5 del libro UTP (2022).
library ieee;
use ieee.std_logic_1164.all;

entity CU is
  port (
    opcode      : in  std_logic_vector(6 downto 0);
    funct3      : in  std_logic_vector(2 downto 0);
    funct7      : in  std_logic_vector(6 downto 0);
    ru_wr       : out std_logic;
    ru_data_src : out std_logic_vector(1 downto 0);
    alu_op      : out std_logic_vector(3 downto 0);
    alu_a_src   : out std_logic;
    alu_b_src   : out std_logic;
    br_op       : out std_logic_vector(3 downto 0);
    dm_wr       : out std_logic;
    dm_ctrl     : out std_logic_vector(2 downto 0)
  );
end entity CU;

architecture rtl of CU is
  -- En R, funct7(5) distingue SUB de ADD y SRA de SRL.
  -- En I aritmetico, funct7(5) solo es relevante para SRAI/SRLI;
  -- para ADDI y las demas operaciones es parte del inmediato con signo.
  function dec_alu(f3 : std_logic_vector(2 downto 0);
                   b30 : std_logic;
                   is_reg : boolean) return std_logic_vector is
  begin
    case f3 is
      when "000" =>
        if is_reg and b30 = '1' then return "1000"; else return "0000"; end if; -- SUB / ADD
      when "001" => return "0001"; -- SLL / SLLI
      when "010" => return "0010"; -- SLT / SLTI
      when "011" => return "0011"; -- SLTU / SLTIU
      when "100" => return "0100"; -- XOR / XORI
      when "101" =>
        if b30 = '1' then return "1101"; else return "0101"; end if; -- SRA(I) / SRL(I)
      when "110" => return "0110"; -- OR / ORI
      when others => return "0111"; -- AND / ANDI
    end case;
  end function dec_alu;
begin
  process (opcode, funct3, funct7)
  begin
    ru_wr       <= '0';
    ru_data_src <= "00";
    alu_op      <= "0000";
    alu_a_src   <= '0';
    alu_b_src   <= '0';
    br_op       <= "0000";
    dm_wr       <= '0';
    dm_ctrl     <= "000"; -- valor neutro cuando no hay acceso a memoria

    case opcode is
      when "0110011" => -- Tipo R
        ru_wr  <= '1';
        alu_op <= dec_alu(funct3, funct7(5), true);

      when "0010011" => -- Tipo I aritmetico / logico
        ru_wr     <= '1';
        alu_b_src <= '1';
        alu_op    <= dec_alu(funct3, funct7(5), false);

      when "0000011" => -- Loads: direccion = rs1 + imm
        ru_wr       <= '1';
        dm_ctrl     <= funct3; -- B/LB, H/LH, W/LW, BU/LBU, HU/LHU
        ru_data_src <= "01";
        alu_b_src   <= '1';
        alu_op      <= "0000";

      when "0100011" => -- Stores: direccion = rs1 + imm
        dm_wr     <= '1';
        dm_ctrl   <= funct3; -- SB, SH o SW
        alu_b_src <= '1';
        alu_op    <= "0000";

      when "1100011" => -- Branch: destino = PC + imm
        alu_a_src <= '1';
        alu_b_src <= '1';
        alu_op    <= "0000";
        br_op     <= '1' & funct3;

      when "0110111" => -- LUI: resultado = inmediato U (PASS_B)
        ru_wr     <= '1';
        alu_b_src <= '1';
        alu_op    <= "1010";

      when "1101111" => -- JAL: rd = PC+4; destino = PC+imm
        ru_wr       <= '1';
        ru_data_src <= "10";
        alu_a_src   <= '1';
        alu_b_src   <= '1';
        alu_op      <= "0000";
        br_op       <= "0001";

      when others => null; -- instruccion no soportada: no modifica estado
    end case;
  end process;
end architecture rtl;
