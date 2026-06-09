-- ============================================================
-- PC Register: 8-bit program counter
-- Loads on every rising clock edge, synchronous reset to 0
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity pcRegister is
  port (
    i_d   : in  std_logic_vector(7 downto 0);
    i_clk : in  std_logic;
    i_rst : in  std_logic;
    o_q   : out std_logic_vector(7 downto 0)
  );
end pcRegister;

architecture structural of pcRegister is
  component dFF_ASR
    port (
      i_d, i_clk, i_rst : in  std_logic;
      o_q, o_qBar       : out std_logic
    );
  end component;
begin
  gen_pc: for i in 0 to 7 generate
    ff_i: dFF_ASR
      port map (
        i_d    => i_d(i),
        i_clk  => i_clk,
        i_rst  => i_rst,
        o_q    => o_q(i),
        o_qBar => open
      );
  end generate;
end structural;