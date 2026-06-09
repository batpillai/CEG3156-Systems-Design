-- ============================================================
-- 8-to-1 MUX (8-bit wide) for register file read ports
-- Built from 2-to-1 muxes in a tree
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity mux8to1_8bit is
  port (
    i_d0, i_d1, i_d2, i_d3 : in  std_logic_vector(7 downto 0);
    i_d4, i_d5, i_d6, i_d7 : in  std_logic_vector(7 downto 0);
    i_sel                   : in  std_logic_vector(2 downto 0);
    o_q                     : out std_logic_vector(7 downto 0)
  );
end mux8to1_8bit;

architecture structural of mux8to1_8bit is
  component mux2to1_8bit
    port (
      i_d0, i_d1 : in  std_logic_vector(7 downto 0);
      i_sel      : in  std_logic;
      o_q        : out std_logic_vector(7 downto 0)
    );
  end component;

  signal s_m01, s_m23, s_m45, s_m67 : std_logic_vector(7 downto 0);
  signal s_m0123, s_m4567           : std_logic_vector(7 downto 0);
begin
  m01: mux2to1_8bit port map (i_d0, i_d1, i_sel(0), s_m01);
  m23: mux2to1_8bit port map (i_d2, i_d3, i_sel(0), s_m23);
  m45: mux2to1_8bit port map (i_d4, i_d5, i_sel(0), s_m45);
  m67: mux2to1_8bit port map (i_d6, i_d7, i_sel(0), s_m67);

  m0123: mux2to1_8bit port map (s_m01, s_m23, i_sel(1), s_m0123);
  m4567: mux2to1_8bit port map (s_m45, s_m67, i_sel(1), s_m4567);

  mFinal: mux2to1_8bit
    port map (s_m0123, s_m4567, i_sel(2), o_q);
end structural;