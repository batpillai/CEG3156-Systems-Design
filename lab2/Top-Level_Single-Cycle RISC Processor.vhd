-- ============================================================
-- Top-Level: Single-Cycle RISC Processor
-- 8-bit datapath, 32-bit instructions, 8x8 register file
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity singleCycleProc is
  port (
    GClock         : in  std_logic;
    GReset         : in  std_logic;
    ValueSelect    : in  std_logic_vector(2 downto 0);
    MuxOut         : out std_logic_vector(7 downto 0);
    InstructionOut : out std_logic_vector(31 downto 0);
    BranchOut      : out std_logic;
    ZeroOut        : out std_logic;
    MemWriteOut    : out std_logic;
    RegWriteOut    : out std_logic
  );
end singleCycleProc;

architecture structural of singleCycleProc is

  -- ===================== Components =====================

  component pcRegister
    port (
      i_d   : in  std_logic_vector(7 downto 0);
      i_clk : in  std_logic;
      i_rst : in  std_logic;
      o_q   : out std_logic_vector(7 downto 0)
    );
  end component;

  component rippleAdder_8bit
    port (
      i_a, i_b : in  std_logic_vector(7 downto 0);
      i_cin    : in  std_logic;
      o_s      : out std_logic_vector(7 downto 0);
      o_cout   : out std_logic
    );
  end component;

  component controlUnit
    port (
      i_opcode   : in  std_logic_vector(5 downto 0);
      o_regDst   : out std_logic;
      o_jump     : out std_logic;
      o_branch   : out std_logic;
      o_memRead  : out std_logic;
      o_memToReg : out std_logic;
      o_aluOp    : out std_logic_vector(1 downto 0);
      o_memWrite : out std_logic;
      o_aluSrc   : out std_logic;
      o_regWrite : out std_logic
    );
  end component;

  component aluControl
    port (
      i_aluOp   : in  std_logic_vector(1 downto 0);
      i_funct   : in  std_logic_vector(5 downto 0);
      o_aluCtrl : out std_logic_vector(2 downto 0)
    );
  end component;

  component registerFile
    port (
      i_clk       : in  std_logic;
      i_rst       : in  std_logic;
      i_regWrite  : in  std_logic;
      i_readReg1  : in  std_logic_vector(2 downto 0);
      i_readReg2  : in  std_logic_vector(2 downto 0);
      i_writeReg  : in  std_logic_vector(2 downto 0);
      i_writeData : in  std_logic_vector(7 downto 0);
      o_readData1 : out std_logic_vector(7 downto 0);
      o_readData2 : out std_logic_vector(7 downto 0)
    );
  end component;

  component alu_8bit
    port (
      i_a      : in  std_logic_vector(7 downto 0);
      i_b      : in  std_logic_vector(7 downto 0);
      i_aluOp  : in  std_logic_vector(2 downto 0);
      o_result : out std_logic_vector(7 downto 0);
      o_zero   : out std_logic;
      o_ovf    : out std_logic
    );
  end component;

  component signExtend
    port (
      i_imm16 : in  std_logic_vector(15 downto 0);
      o_ext8  : out std_logic_vector(7 downto 0)
    );
  end component;

  component shiftLeft2_8bit
    port (
      i_d : in  std_logic_vector(7 downto 0);
      o_q : out std_logic_vector(7 downto 0)
    );
  end component;

  component mux2to1_8bit
    port (
      i_d0, i_d1 : in  std_logic_vector(7 downto 0);
      i_sel      : in  std_logic;
      o_q        : out std_logic_vector(7 downto 0)
    );
  end component;

  component mux2to1_3bit
    port (
      i_d0, i_d1 : in  std_logic_vector(2 downto 0);
      i_sel      : in  std_logic;
      o_q        : out std_logic_vector(2 downto 0)
    );
  end component;

  component outputMux
    port (
      i_pc        : in  std_logic_vector(7 downto 0);
      i_aluResult : in  std_logic_vector(7 downto 0);
      i_readData1 : in  std_logic_vector(7 downto 0);
      i_readData2 : in  std_logic_vector(7 downto 0);
      i_writeData : in  std_logic_vector(7 downto 0);
      i_ctrlInfo  : in  std_logic_vector(7 downto 0);
      i_sel       : in  std_logic_vector(2 downto 0);
      o_muxOut    : out std_logic_vector(7 downto 0)
    );
  end component;

  -- Instruction Memory (LPM ROM 256x32)
  component InstMem
    port (
      address : in  std_logic_vector(7 downto 0);
      clock   : in  std_logic;
      q       : out std_logic_vector(31 downto 0)
    );
  end component;

  -- Data Memory (LPM RAM 2-PORT 256x8)
  component DataMem
    port (
      clock     : in  std_logic;
      data      : in  std_logic_vector(7 downto 0);
      rdaddress : in  std_logic_vector(7 downto 0);
      wraddress : in  std_logic_vector(7 downto 0);
      wren      : in  std_logic;
      q         : out std_logic_vector(7 downto 0)
    );
  end component;

  -- ===================== Signals =====================

  -- PC
  signal s_pcIn, s_pcOut         : std_logic_vector(7 downto 0);
  signal s_pcPlus4               : std_logic_vector(7 downto 0);
  signal s_pcAdderCout           : std_logic;

  -- Instruction
  signal s_instruction           : std_logic_vector(31 downto 0);

  -- Control
  signal s_regDst, s_jump        : std_logic;
  signal s_branch, s_memRead     : std_logic;
  signal s_memToReg, s_memWrite  : std_logic;
  signal s_aluSrc, s_regWrite    : std_logic;
  signal s_aluOp                 : std_logic_vector(1 downto 0);

  -- ALU control
  signal s_aluCtrl               : std_logic_vector(2 downto 0);

  -- Register file
  signal s_readReg1, s_readReg2  : std_logic_vector(2 downto 0);
  signal s_writeReg              : std_logic_vector(2 downto 0);
  signal s_writeRegRt, s_writeRegRd : std_logic_vector(2 downto 0);
  signal s_readData1, s_readData2: std_logic_vector(7 downto 0);
  signal s_writeData             : std_logic_vector(7 downto 0);

  -- Sign extend and shift
  signal s_signExt               : std_logic_vector(7 downto 0);
  signal s_shiftedExt            : std_logic_vector(7 downto 0);

  -- ALU
  signal s_aluB                  : std_logic_vector(7 downto 0);
  signal s_aluResult             : std_logic_vector(7 downto 0);
  signal s_zero, s_ovf           : std_logic;

  -- Data memory
  signal s_dmReadData            : std_logic_vector(7 downto 0);

  -- Branch
  signal s_branchTarget          : std_logic_vector(7 downto 0);
  signal s_branchAdderCout       : std_logic;
  signal s_branchTaken           : std_logic;
  signal s_branchMuxOut          : std_logic_vector(7 downto 0);

  -- Jump
  signal s_jumpAddr              : std_logic_vector(7 downto 0);

  -- Output mux
  signal s_ctrlInfo              : std_logic_vector(7 downto 0);

begin

  -- ================== PC ==================

  pc: pcRegister
    port map (
      i_d   => s_pcIn,
      i_clk => GClock,
      i_rst => GReset,
      o_q   => s_pcOut
    );

  pcAdder: rippleAdder_8bit
    port map (
      i_a    => s_pcOut,
      i_b    => "00000100",
      i_cin  => '0',
      o_s    => s_pcPlus4,
      o_cout => s_pcAdderCout
    );

  -- ================== Instruction Memory ==================

  imem: InstMem
    port map (
      address => s_pcOut,
      clock   => GClock,
      q       => s_instruction
    );

  InstructionOut <= s_instruction;

  -- ================== Control Unit ==================

  ctrl: controlUnit
    port map (
      i_opcode   => s_instruction(31 downto 26),
      o_regDst   => s_regDst,
      o_jump     => s_jump,
      o_branch   => s_branch,
      o_memRead  => s_memRead,
      o_memToReg => s_memToReg,
      o_aluOp    => s_aluOp,
      o_memWrite => s_memWrite,
      o_aluSrc   => s_aluSrc,
      o_regWrite => s_regWrite
    );

  BranchOut   <= s_branch;
  MemWriteOut <= s_memWrite;
  RegWriteOut <= s_regWrite;

  -- ================== ALU Control ==================

  aluCtrl_inst: aluControl
    port map (
      i_aluOp   => s_aluOp,
      i_funct   => s_instruction(5 downto 0),
      o_aluCtrl => s_aluCtrl
    );

  -- ================== Register File ==================

  s_readReg1   <= s_instruction(23 downto 21);
  s_readReg2   <= s_instruction(18 downto 16);
  s_writeRegRt <= s_instruction(18 downto 16);
  s_writeRegRd <= s_instruction(13 downto 11);

  regDstMux: mux2to1_3bit
    port map (
      i_d0  => s_writeRegRt,
      i_d1  => s_writeRegRd,
      i_sel => s_regDst,
      o_q   => s_writeReg
    );

  regFile: registerFile
    port map (
      i_clk       => GClock,
      i_rst       => GReset,
      i_regWrite  => s_regWrite,
      i_readReg1  => s_readReg1,
      i_readReg2  => s_readReg2,
      i_writeReg  => s_writeReg,
      i_writeData => s_writeData,
      o_readData1 => s_readData1,
      o_readData2 => s_readData2
    );

  -- ================== Sign Extend ==================

  signExt_inst: signExtend
    port map (
      i_imm16 => s_instruction(15 downto 0),
      o_ext8  => s_signExt
    );

  -- ================== ALU Source Mux ==================

  aluSrcMux: mux2to1_8bit
    port map (
      i_d0  => s_readData2,
      i_d1  => s_signExt,
      i_sel => s_aluSrc,
      o_q   => s_aluB
    );

  -- ================== ALU ==================

  mainAlu: alu_8bit
    port map (
      i_a      => s_readData1,
      i_b      => s_aluB,
      i_aluOp  => s_aluCtrl,
      o_result => s_aluResult,
      o_zero   => s_zero,
      o_ovf    => s_ovf
    );

  ZeroOut <= s_zero;

  -- ================== Data Memory ==================

  dmem: DataMem
    port map (
      clock     => GClock,
      data      => s_readData2,
      rdaddress => s_aluResult,
      wraddress => s_aluResult,
      wren      => s_memWrite,
      q         => s_dmReadData
    );

  memToRegMux: mux2to1_8bit
    port map (
      i_d0  => s_aluResult,
      i_d1  => s_dmReadData,
      i_sel => s_memToReg,
      o_q   => s_writeData
    );

  -- ================== Branch Logic ==================

  branchShift: shiftLeft2_8bit
    port map (
      i_d => s_signExt,
      o_q => s_shiftedExt
    );

  branchAdder: rippleAdder_8bit
    port map (
      i_a    => s_pcPlus4,
      i_b    => s_shiftedExt,
      i_cin  => '0',
      o_s    => s_branchTarget,
      o_cout => s_branchAdderCout
    );

  s_branchTaken <= s_branch and s_zero;

  branchMux: mux2to1_8bit
    port map (
      i_d0  => s_pcPlus4,
      i_d1  => s_branchTarget,
      i_sel => s_branchTaken,
      o_q   => s_branchMuxOut
    );

  -- ================== Jump Logic ==================

  s_jumpAddr(7 downto 2) <= s_instruction(5 downto 0);
  s_jumpAddr(1 downto 0) <= "00";

  jumpMux: mux2to1_8bit
    port map (
      i_d0  => s_branchMuxOut,
      i_d1  => s_jumpAddr,
      i_sel => s_jump,
      o_q   => s_pcIn
    );

  -- ================== Output Mux ==================

  s_ctrlInfo(7) <= '0';
  s_ctrlInfo(6) <= s_regDst;
  s_ctrlInfo(5) <= s_jump;
  s_ctrlInfo(4) <= s_memRead;
  s_ctrlInfo(3) <= s_memToReg;
  s_ctrlInfo(2) <= s_aluOp(1);
  s_ctrlInfo(1) <= s_aluOp(0);
  s_ctrlInfo(0) <= s_aluSrc;

  dispMux: outputMux
    port map (
      i_pc        => s_pcOut,
      i_aluResult => s_aluResult,
      i_readData1 => s_readData1,
      i_readData2 => s_readData2,
      i_writeData => s_writeData,
      i_ctrlInfo  => s_ctrlInfo,
      i_sel       => ValueSelect,
      o_muxOut    => MuxOut
    );

end structural;