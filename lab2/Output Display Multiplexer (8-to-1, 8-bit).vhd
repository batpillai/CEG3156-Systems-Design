-- ============================================================
-- Output Display Multiplexer (8-to-1, 8-bit)
-- Controlled by ValueSelect[2:0]
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity outputMux is
  port (
    i_pc        : in  std_logic_vector(7 downto 0);
    i_aluResult : in  std_logic_vector(7 downto 0);
    i_readData1 : in  std_logic_vector(7 downto 0);
    i_readData2 : in  std_logic_vector(7 downto 0);
    i_writeData : in  std_logic_vector(7 downto 0);
    i_ctrlInfo  : in  std_logic_vector(7 downto 0);
    i_sel       : in  std_logic_vector(2 downto 0);
    o_muxOut    : out std_logic_vector(7 downto 0)
  );
end outputMux;

architecture structural of outputMux is
  component mux8to1_8bit
    port (
      i_d0, i_d1, i_d2, i_d3 : in std_logic_vector(7 downto 0);
      i_d4, i_d5, i_d6, i_d7 : in std_logic_vector(7 downto 0);
      i_sel                   : in std_logic_vector(2 downto 0);
      o_q                     : out std_logic_vector(7 downto 0)
    );
  end component;
begin
  mux: mux8to1_8bit
    port map (
      i_d0 => i_pc,
      i_d1 => i_aluResult,
      i_d2 => i_readData1,
      i_d3 => i_readData2,
      i_d4 => i_writeData,
      i_d5 => i_ctrlInfo,
      i_d6 => i_ctrlInfo,
      i_d7 => i_ctrlInfo,
      i_sel => i_sel,
      o_q  => o_muxOut
    );
end structural;