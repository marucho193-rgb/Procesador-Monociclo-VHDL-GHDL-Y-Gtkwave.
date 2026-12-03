library ieee;
use ieee.std_logic_1164.all;

entity CU_tb is end entity CU_tb;

architecture sim of CU_tb is
  signal opcode : std_logic_vector(6 downto 0) := (others => '0');
  signal f3     : std_logic_vector(2 downto 0) := (others => '0');
  signal f7     : std_logic_vector(6 downto 0) := (others => '0');
  signal ru_wr, a_src, b_src, dm_wr : std_logic;
  signal ru_src : std_logic_vector(1 downto 0);
  signal alu_op, br_op : std_logic_vector(3 downto 0);
  signal dm_ctrl : std_logic_vector(2 downto 0);
begin
  dut : entity work.CU port map (
    opcode => opcode, funct3 => f3, funct7 => f7, ru_wr => ru_wr,
    ru_data_src => ru_src, alu_op => alu_op, alu_a_src => a_src,
    alu_b_src => b_src, br_op => br_op, dm_wr => dm_wr, dm_ctrl => dm_ctrl
  );

  process
    procedure t(o : std_logic_vector(6 downto 0); x3 : std_logic_vector(2 downto 0);
                x7 : std_logic_vector(6 downto 0);
                eruwr : std_logic; esrc : std_logic_vector(1 downto 0); eop : std_logic_vector(3 downto 0);
                ea, eb : std_logic; ebr : std_logic_vector(3 downto 0); edmw : std_logic;
                edmc : std_logic_vector(2 downto 0); n : string) is
    begin
      opcode <= o; f3 <= x3; f7 <= x7; wait for 1 ns;
      assert ru_wr = eruwr and ru_src = esrc and alu_op = eop and a_src = ea and b_src = eb
             and br_op = ebr and dm_wr = edmw and dm_ctrl = edmc
        report "CU " & n & ": senales de control incorrectas" severity error;
    end procedure;
    constant X : std_logic_vector(2 downto 0) := "000";
  begin
    --              opcode    f3      f7          RUWr src ALUOp  A   B   BrOp DMWr DMCtrl
    t("0110011","000","0000000",'1',"00","0000",'0','0',"0000",'0',X,"ADD");
    t("0110011","000","0100000",'1',"00","1000",'0','0',"0000",'0',X,"SUB");
    t("0110011","001","0000000",'1',"00","0001",'0','0',"0000",'0',X,"SLL");
    t("0110011","010","0000000",'1',"00","0010",'0','0',"0000",'0',X,"SLT");
    t("0110011","011","0000000",'1',"00","0011",'0','0',"0000",'0',X,"SLTU");
    t("0110011","100","0000000",'1',"00","0100",'0','0',"0000",'0',X,"XOR");
    t("0110011","101","0000000",'1',"00","0101",'0','0',"0000",'0',X,"SRL");
    t("0110011","101","0100000",'1',"00","1101",'0','0',"0000",'0',X,"SRA");
    t("0110011","110","0000000",'1',"00","0110",'0','0',"0000",'0',X,"OR");
    t("0110011","111","0000000",'1',"00","0111",'0','0',"0000",'0',X,"AND");
    t("0010011","000","1111111",'1',"00","0000",'0','1',"0000",'0',X,"ADDI: bit 30 es inmediato");
    t("0010011","001","0000000",'1',"00","0001",'0','1',"0000",'0',X,"SLLI");
    t("0010011","010","0000000",'1',"00","0010",'0','1',"0000",'0',X,"SLTI");
    t("0010011","011","0000000",'1',"00","0011",'0','1',"0000",'0',X,"SLTIU");
    t("0010011","100","0000000",'1',"00","0100",'0','1',"0000",'0',X,"XORI");
    t("0010011","101","0000000",'1',"00","0101",'0','1',"0000",'0',X,"SRLI");
    t("0010011","101","0100000",'1',"00","1101",'0','1',"0000",'0',X,"SRAI");
    t("0010011","110","0000000",'1',"00","0110",'0','1',"0000",'0',X,"ORI");
    t("0010011","111","0000000",'1',"00","0111",'0','1',"0000",'0',X,"ANDI");
    t("0000011","000","0000000",'1',"01","0000",'0','1',"0000",'0',"000","LB");
    t("0000011","001","0000000",'1',"01","0000",'0','1',"0000",'0',"001","LH");
    t("0000011","010","0000000",'1',"01","0000",'0','1',"0000",'0',"010","LW");
    t("0000011","100","0000000",'1',"01","0000",'0','1',"0000",'0',"100","LBU");
    t("0000011","101","0000000",'1',"01","0000",'0','1',"0000",'0',"101","LHU");
    t("0100011","000","0000000",'0',"00","0000",'0','1',"0000",'1',"000","SB");
    t("0100011","001","0000000",'0',"00","0000",'0','1',"0000",'1',"001","SH");
    t("0100011","010","0000000",'0',"00","0000",'0','1',"0000",'1',"010","SW");
    t("1100011","000","0000000",'0',"00","0000",'1','1',"1000",'0',X,"BEQ");
    t("1100011","001","0000000",'0',"00","0000",'1','1',"1001",'0',X,"BNE");
    t("1100011","100","0000000",'0',"00","0000",'1','1',"1100",'0',X,"BLT");
    t("1100011","101","0000000",'0',"00","0000",'1','1',"1101",'0',X,"BGE");
    t("1100011","110","0000000",'0',"00","0000",'1','1',"1110",'0',X,"BLTU");
    t("1100011","111","0000000",'0',"00","0000",'1','1',"1111",'0',X,"BGEU");
    t("0110111","000","0000000",'1',"00","1010",'0','1',"0000",'0',X,"LUI");
    t("1101111","000","0000000",'1',"10","0000",'1','1',"0001",'0',X,"JAL");
    t("0000000","000","0000000",'0',"00","0000",'0','0',"0000",'0',X,"opcode invalido");
    report "CU_tb: todas las decodificaciones terminaron" severity note;
    wait;
  end process;
end architecture sim;
