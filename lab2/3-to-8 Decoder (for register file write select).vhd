-- ============================================================
-- 3-to-8 Decoder (for register file write select)
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity decoder3to8 is
  port (
    i_addr : in  std_logic_vector(2 downto 0);
    i_en   : in  std_logic;
    o_sel  : out std_logic_vector(7 downto 0)
  );
end decoder3to8;

architecture structural of decoder3to8 is
  signal s_a0Bar, s_a1Bar, s_a2Bar : std_logic;
begin
  s_a0Bar <= not i_addr(0);
  s_a1Bar <= not i_addr(1);
  s_a2Bar <= not i_addr(2);

  o_sel(0) <= s_a2Bar and s_a1Bar and s_a0Bar and i_en;
  o_sel(1) <= s_a2Bar and s_a1Bar and i_addr(0) and i_en;
  o_sel(2) <= s_a2Bar and i_addr(1) and s_a0Bar and i_en;
  o_sel(3) <= s_a2Bar and i_addr(1) and i_addr(0) and i_en;
  o_sel(4) <= i_addr(2) and s_a1Bar and s_a0Bar and i_en;
  o_sel(5) <= i_addr(2) and s_a1Bar and i_addr(0) and i_en;
  o_sel(6) <= i_addr(2) and i_addr(1) and s_a0Bar and i_en;
  o_sel(7) <= i_addr(2) and i_addr(1) and i_addr(0) and i_en;
end structural;