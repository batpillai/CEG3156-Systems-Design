-- ============================================================
-- 2-to-1 MUX (1-bit)
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity mux2to1_1bit is
  port (
    i_d0  : in  std_logic;
    i_d1  : in  std_logic;
    i_sel : in  std_logic;
    o_q   : out std_logic
  );
end mux2to1_1bit;

architecture structural of mux2to1_1bit is
  signal s_selBar    : std_logic;
  signal s_d0_gated  : std_logic;
  signal s_d1_gated  : std_logic;
begin
  s_selBar   <= not i_sel;
  s_d0_gated <= i_d0 and s_selBar;
  s_d1_gated <= i_d1 and i_sel;
  o_q        <= s_d0_gated or s_d1_gated;
end structural;