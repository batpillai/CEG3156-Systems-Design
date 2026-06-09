-- ============================================================
-- 1-bit ALU Slice
-- Operations via ALUOp(2 downto 0):
--   000 = AND
--   001 = OR
--   010 = ADD
--   110 = SUB
--   111 = SLT (only bit 0 slice uses set input)
-- Binvert/Bnegate is ALUOp(2)
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity aluSlice_1bit is
  port (
    i_a       : in  std_logic;
    i_b       : in  std_logic;
    i_cin     : in  std_logic;
    i_less    : in  std_logic;  -- for SLT
    i_aluOp   : in  std_logic_vector(2 downto 0);
    o_result  : out std_logic;
    o_cout    : out std_logic;
    o_set     : out std_logic   -- sum output for SLT
  );
end aluSlice_1bit;

architecture structural of aluSlice_1bit is
  component fullAdder_1bit
    port (
      i_a, i_b, i_cin : in  std_logic;
      o_s, o_cout     : out std_logic
    );
  end component;

  component mux2to1_1bit
    port (
      i_d0, i_d1, i_sel : in  std_logic;
      o_q               : out std_logic
    );
  end component;

  signal s_bInv       : std_logic;
  signal s_bMuxOut    : std_logic;
  signal s_andResult  : std_logic;
  signal s_orResult   : std_logic;
  signal s_addResult  : std_logic;
  signal s_cout       : std_logic;
  signal s_mux01      : std_logic;
  signal s_mux23      : std_logic;
begin
  -- Invert b when ALUOp(2) = '1' (for SUB/SLT)
  s_bInv <= not i_b;

  bMux: mux2to1_1bit
    port map (
      i_d0  => i_b,
      i_d1  => s_bInv,
      i_sel => i_aluOp(2),
      o_q   => s_bMuxOut
    );

  -- AND / OR
  s_andResult <= i_a and s_bMuxOut;
  s_orResult  <= i_a or s_bMuxOut;

  -- Adder
  fa: fullAdder_1bit
    port map (
      i_a    => i_a,
      i_b    => s_bMuxOut,
      i_cin  => i_cin,
      o_s    => s_addResult,
      o_cout => s_cout
    );

  o_cout <= s_cout;
  o_set  <= s_addResult;

  -- 4-to-1 mux built from 2-to-1 muxes
  -- sel = ALUOp(1 downto 0)
  -- 00 -> AND, 01 -> OR, 10 -> ADD, 11 -> SLT(less)
  mux_lo: mux2to1_1bit
    port map (
      i_d0  => s_andResult,
      i_d1  => s_orResult,
      i_sel => i_aluOp(0),
      o_q   => s_mux01
    );

  mux_hi: mux2to1_1bit
    port map (
      i_d0  => s_addResult,
      i_d1  => i_less,
      i_sel => i_aluOp(0),
      o_q   => s_mux23
    );

  mux_final: mux2to1_1bit
    port map (
      i_d0  => s_mux01,
      i_d1  => s_mux23,
      i_sel => i_aluOp(1),
      o_q   => o_result
    );
end structural;