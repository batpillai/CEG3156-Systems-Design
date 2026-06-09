-- ============================================================
-- Main Control Unit (structural, gate-level)
-- Input: opcode (6 bits) = instruction[31:26]
-- Outputs: RegDst, Jump, Branch, MemRead, MemtoReg,
--          ALUOp(1:0), MemWrite, ALUSrc, RegWrite
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity controlUnit is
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
end controlUnit;

architecture structural of controlUnit is
  signal s_op5Bar, s_op4Bar, s_op3Bar : std_logic;
  signal s_op2Bar, s_op1Bar, s_op0Bar : std_logic;
  signal s_isRtype, s_isLw, s_isSw   : std_logic;
  signal s_isBeq, s_isJ              : std_logic;
begin
  -- Invert opcode bits
  s_op5Bar <= not i_opcode(5);
  s_op4Bar <= not i_opcode(4);
  s_op3Bar <= not i_opcode(3);
  s_op2Bar <= not i_opcode(2);
  s_op1Bar <= not i_opcode(1);
  s_op0Bar <= not i_opcode(0);

  -- Instruction detection (AND of 6 bits each)
  -- R-type: 000000
  s_isRtype <= s_op5Bar and s_op4Bar and s_op3Bar
               and s_op2Bar and s_op1Bar and s_op0Bar;

  -- lw: 100011
  s_isLw <= i_opcode(5) and s_op4Bar and s_op3Bar
            and s_op2Bar and i_opcode(1) and i_opcode(0);

  -- sw: 101011
  s_isSw <= i_opcode(5) and s_op4Bar and i_opcode(3)
            and s_op2Bar and i_opcode(1) and i_opcode(0);

  -- beq: 000100
  s_isBeq <= s_op5Bar and s_op4Bar and s_op3Bar
             and i_opcode(2) and s_op1Bar and s_op0Bar;

  -- j: 000010
  s_isJ <= s_op5Bar and s_op4Bar and s_op3Bar
           and s_op2Bar and i_opcode(1) and s_op0Bar;

  -- Control signal generation
  o_regDst   <= s_isRtype;
  o_jump     <= s_isJ;
  o_branch   <= s_isBeq;
  o_memRead  <= s_isLw;
  o_memToReg <= s_isLw;
  o_aluOp(1) <= s_isRtype;
  o_aluOp(0) <= s_isBeq;
  o_memWrite <= s_isSw;
  o_aluSrc   <= s_isLw or s_isSw;
  o_regWrite <= s_isRtype or s_isLw;
end structural;