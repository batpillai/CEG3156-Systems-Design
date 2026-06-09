-- ============================================================
-- 8-bit Ripple Carry Adder
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity rippleAdder_8bit is
  port (
    i_a    : in  std_logic_vector(7 downto 0);
    i_b    : in  std_logic_vector(7 downto 0);
    i_cin  : in  std_logic;
    o_s    : out std_logic_vector(7 downto 0);
    o_cout : out std_logic
  );
end rippleAdder_8bit;

architecture structural of rippleAdder_8bit is
  component fullAdder_1bit
    port (
      i_a, i_b, i_cin : in  std_logic;
      o_s, o_cout     : out std_logic
    );
  end component;

  signal s_carry : std_logic_vector(8 downto 0);
begin
  s_carry(0) <= i_cin;

  gen_add: for i in 0 to 7 generate
    fa_i: fullAdder_1bit
      port map (
        i_a    => i_a(i),
        i_b    => i_b(i),
        i_cin  => s_carry(i),
        o_s    => o_s(i),
        o_cout => s_carry(i + 1)
      );
  end generate;

  o_cout <= s_carry(8);
end structural;