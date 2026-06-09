-- ============================================================
-- 1-bit Full Adder (gate-level structural)
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity fullAdder_1bit is
  port (
    i_a    : in  std_logic;
    i_b    : in  std_logic;
    i_cin  : in  std_logic;
    o_s    : out std_logic;
    o_cout : out std_logic
  );
end fullAdder_1bit;

architecture structural of fullAdder_1bit is
  signal s_axorb  : std_logic;
  signal s_a_and_b : std_logic;
  signal s_axorb_and_cin : std_logic;
begin
  s_axorb          <= i_a xor i_b;
  o_s              <= s_axorb xor i_cin;
  s_a_and_b        <= i_a and i_b;
  s_axorb_and_cin  <= s_axorb and i_cin;
  o_cout           <= s_a_and_b or s_axorb_and_cin;
end structural;