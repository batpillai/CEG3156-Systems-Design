-- ============================================================
-- ALU Control Unit (structural, gate-level)
-- Inputs: ALUOp(1:0), funct(5:0) = instruction[5:0]
-- Output: aluCtrl(2:0) to 8-bit ALU
--   000=AND, 001=OR, 010=ADD, 110=SUB, 111=SLT
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity aluControl is
  port (
    i_aluOp  : in  std_logic_vector(1 downto 0);
    i_funct  : in  std_logic_vector(5 downto 0);
    o_aluCtrl: out std_logic_vector(2 downto 0)
  );
end aluControl;

architecture structural of aluControl is
  signal s_aluOp1_and_f1 : std_logic;
  signal s_aluOp1Bar     : std_logic;
  signal s_f2Bar          : std_logic;
  signal s_f0_or_f3       : std_logic;
begin
  -- aluCtrl(2) = ALUOp(0) OR (ALUOp(1) AND funct(1))
  s_aluOp1_and_f1 <= i_aluOp(1) and i_funct(1);
  o_aluCtrl(2)    <= i_aluOp(0) or s_aluOp1_and_f1;

  -- aluCtrl(1) = (NOT ALUOp(1)) OR (NOT funct(2))
  s_aluOp1Bar <= not i_aluOp(1);
  s_f2Bar     <= not i_funct(2);
  o_aluCtrl(1) <= s_aluOp1Bar or s_f2Bar;

  -- aluCtrl(0) = ALUOp(1) AND (funct(0) OR funct(3))
  s_f0_or_f3   <= i_funct(0) or i_funct(3);
  o_aluCtrl(0) <= i_aluOp(1) and s_f0_or_f3;
end structural;