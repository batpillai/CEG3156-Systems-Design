-- ============================================================
-- 8-bit ALU (from 1-bit ALU slices)
-- ALUOp(2 downto 0):
--   000=AND, 001=OR, 010=ADD, 110=SUB, 111=SLT
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity alu_8bit is
  port (
    i_a      : in  std_logic_vector(7 downto 0);
    i_b      : in  std_logic_vector(7 downto 0);
    i_aluOp  : in  std_logic_vector(2 downto 0);
    o_result : out std_logic_vector(7 downto 0);
    o_zero   : out std_logic;
    o_ovf    : out std_logic
  );
end alu_8bit;

architecture structural of alu_8bit is
  component aluSlice_1bit
    port (
      i_a, i_b, i_cin, i_less : in  std_logic;
      i_aluOp                 : in  std_logic_vector(2 downto 0);
      o_result, o_cout, o_set : out std_logic
    );
  end component;

  signal s_carry  : std_logic_vector(8 downto 0);
  signal s_result : std_logic_vector(7 downto 0);
  signal s_set    : std_logic_vector(7 downto 0);
  signal s_zero   : std_logic;
  signal s_orTree : std_logic_vector(7 downto 0);
begin
  -- Carry-in = Binvert (ALUOp(2)) for SUB/SLT (2's complement)
  s_carry(0) <= i_aluOp(2);

  -- Bit 0: i_less = s_set(7) (MSB set output for SLT)
  slice0: aluSlice_1bit
    port map (
      i_a      => i_a(0),
      i_b      => i_b(0),
      i_cin    => s_carry(0),
      i_less   => s_set(7),
      i_aluOp  => i_aluOp,
      o_result => s_result(0),
      o_cout   => s_carry(1),
      o_set    => s_set(0)
    );

  -- Bits 1 to 7: i_less = '0'
  gen_slices: for i in 1 to 7 generate
    slice_i: aluSlice_1bit
      port map (
        i_a      => i_a(i),
        i_b      => i_b(i),
        i_cin    => s_carry(i),
        i_less   => '0',
        i_aluOp  => i_aluOp,
        o_result => s_result(i),
        o_cout   => s_carry(i + 1),
        o_set    => s_set(i)
      );
  end generate;

  o_result <= s_result;

  -- Overflow on MSB
  o_ovf <= s_carry(7) xor s_carry(8);

  -- Zero detection: NOR of all result bits
  s_orTree(0) <= s_result(0);
  gen_or: for i in 1 to 7 generate
    s_orTree(i) <= s_orTree(i - 1) or s_result(i);
  end generate;

  o_zero <= not s_orTree(7);
end structural;