-- ============================================================
-- D Flip-Flop with synchronous reset
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity dFF_ASR is
  port (
    i_d    : in  std_logic;
    i_clk  : in  std_logic;
    i_rst  : in  std_logic;
    o_q    : out std_logic;
    o_qBar : out std_logic
  );
end dFF_ASR;

architecture structural of dFF_ASR is
  signal s_q, s_qBar : std_logic;
  signal s_d_and_clk, s_nrst : std_logic;
  signal s_dBar, s_dBar_and_clk : std_logic;
  signal s_clkBar : std_logic;
  signal s_S, s_R : std_logic;
begin
  -- Gated SR latch approach using NAND gates
  -- Active-low reset clears output
  s_dBar   <= not i_d;
  s_clkBar <= not i_clk;

  s_d_and_clk    <= i_d and i_clk;
  s_dBar_and_clk <= s_dBar and i_clk;

  s_S <= not (s_d_and_clk);
  s_R <= not (s_dBar_and_clk);

  s_q    <= not (s_S and s_qBar and i_rst);
  s_qBar <= not (s_R and s_q);

  o_q    <= s_q;
  o_qBar <= s_qBar;
end structural;