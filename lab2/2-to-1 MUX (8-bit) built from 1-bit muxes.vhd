-- ============================================================
-- 2-to-1 MUX (8-bit) built from 1-bit muxes
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity mux2to1_8bit is
  port (
    i_d0  : in  std_logic_vector(7 downto 0);
    i_d1  : in  std_logic_vector(7 downto 0);
    i_sel : in  std_logic;
    o_q   : out std_logic_vector(7 downto 0)
  );
end mux2to1_8bit;

architecture structural of mux2to1_8bit is
  component mux2to1_1bit
    port (
      i_d0, i_d1, i_sel : in  std_logic;
      o_q               : out std_logic
    );
  end component;
begin
  gen_mux: for i in 0 to 7 generate
    mux_i: mux2to1_1bit
      port map (
        i_d0  => i_d0(i),
        i_d1  => i_d1(i),
        i_sel => i_sel,
        o_q   => o_q(i)
      );
  end generate;
end structural;