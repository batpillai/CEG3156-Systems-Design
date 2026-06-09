-- ============================================================
-- Shift Left 2 (8-bit): shifts input left by 2 positions
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity shiftLeft2_8bit is
  port (
    i_d : in  std_logic_vector(7 downto 0);
    o_q : out std_logic_vector(7 downto 0)
  );
end shiftLeft2_8bit;

architecture structural of shiftLeft2_8bit is
begin
  o_q(0) <= '0';
  o_q(1) <= '0';
  o_q(2) <= i_d(0);
  o_q(3) <= i_d(1);
  o_q(4) <= i_d(2);
  o_q(5) <= i_d(3);
  o_q(6) <= i_d(4);
  o_q(7) <= i_d(5);
end structural;