-- ============================================================
-- Sign Extender: 16-bit to 8-bit (take lower 8 bits,
-- but for branch offset the sign bit is bit 7)
-- In our 8-bit datapath, we sign-extend the lower 8 bits
-- of the 16-bit immediate (bits 15-0 of instruction).
-- Actually: just pass through bits 7 downto 0 since
-- datapath is 8-bit. Sign is already in bit 7.
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity signExtend is
  port (
    i_imm16 : in  std_logic_vector(15 downto 0);
    o_ext8  : out std_logic_vector(7 downto 0)
  );
end signExtend;

architecture structural of signExtend is
begin
  -- For 8-bit datapath, the immediate is the lower 8 bits
  o_ext8 <= i_imm16(7 downto 0);
end structural;