-- ============================================================
-- 8-bit register (from D flip-flops) with enable and reset
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity reg8bit is
  port (
    i_d    : in  std_logic_vector(7 downto 0);
    i_clk  : in  std_logic;
    i_rst  : in  std_logic;
    i_en   : in  std_logic;
    o_q    : out std_logic_vector(7 downto 0)
  );
end reg8bit;

architecture structural of reg8bit is
  component dFF_ASR
    port (
      i_d, i_clk, i_rst : in  std_logic;
      o_q, o_qBar       : out std_logic
    );
  end component;

  component mux2to1_1bit
    port (
      i_d0, i_d1, i_sel : in  std_logic;
      o_q               : out std_logic
    );
  end component;

  signal s_muxOut : std_logic_vector(7 downto 0);
  signal s_q      : std_logic_vector(7 downto 0);
begin
  gen_reg: for i in 0 to 7 generate
    mux_i: mux2to1_1bit
      port map (
        i_d0  => s_q(i),
        i_d1  => i_d(i),
        i_sel => i_en,
        o_q   => s_muxOut(i)
      );

    ff_i: dFF_ASR
      port map (
        i_d    => s_muxOut(i),
        i_clk  => i_clk,
        i_rst  => i_rst,
        o_q    => s_q(i),
        o_qBar => open
      );
  end generate;

  o_q <= s_q;
end structural;