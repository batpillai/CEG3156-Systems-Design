-- ============================================================
-- Register File: 8 registers x 8-bit
-- 2 read ports, 1 write port
-- Register $0 is hardwired to 0
-- ============================================================
library ieee;
use ieee.std_logic_1164.all;

entity registerFile is
  port (
    i_clk       : in  std_logic;
    i_rst       : in  std_logic;
    i_regWrite  : in  std_logic;
    i_readReg1  : in  std_logic_vector(2 downto 0);
    i_readReg2  : in  std_logic_vector(2 downto 0);
    i_writeReg  : in  std_logic_vector(2 downto 0);
    i_writeData : in  std_logic_vector(7 downto 0);
    o_readData1 : out std_logic_vector(7 downto 0);
    o_readData2 : out std_logic_vector(7 downto 0)
  );
end registerFile;

architecture structural of registerFile is
  component reg8bit
    port (
      i_d   : in  std_logic_vector(7 downto 0);
      i_clk : in  std_logic;
      i_rst : in  std_logic;
      i_en  : in  std_logic;
      o_q   : out std_logic_vector(7 downto 0)
    );
  end component;

  component decoder3to8
    port (
      i_addr : in  std_logic_vector(2 downto 0);
      i_en   : in  std_logic;
      o_sel  : out std_logic_vector(7 downto 0)
    );
  end component;

  component mux8to1_8bit
    port (
      i_d0, i_d1, i_d2, i_d3 : in  std_logic_vector(7 downto 0);
      i_d4, i_d5, i_d6, i_d7 : in  std_logic_vector(7 downto 0);
      i_sel                   : in  std_logic_vector(2 downto 0);
      o_q                     : out std_logic_vector(7 downto 0)
    );
  end component;

  type regArray is array (0 to 7) of std_logic_vector(7 downto 0);
  signal s_regOut : regArray;
  signal s_wEn    : std_logic_vector(7 downto 0);

begin
  -- Decode write address
  dec: decoder3to8
    port map (
      i_addr => i_writeReg,
      i_en   => i_regWrite,
      o_sel  => s_wEn
    );

  -- Register 0 hardwired to zero (never written)
  s_regOut(0) <= "00000000";

  -- Registers 1 to 7
  gen_regs: for i in 1 to 7 generate
    reg_i: reg8bit
      port map (
        i_d   => i_writeData,
        i_clk => i_clk,
        i_rst => i_rst,
        i_en  => s_wEn(i),
        o_q   => s_regOut(i)
      );
  end generate;

  -- Read port 1
  readMux1: mux8to1_8bit
    port map (
      s_regOut(0), s_regOut(1), s_regOut(2), s_regOut(3),
      s_regOut(4), s_regOut(5), s_regOut(6), s_regOut(7),
      i_readReg1, o_readData1
    );

  -- Read port 2
  readMux2: mux8to1_8bit
    port map (
      s_regOut(0), s_regOut(1), s_regOut(2), s_regOut(3),
      s_regOut(4), s_regOut(5), s_regOut(6), s_regOut(7),
      i_readReg2, o_readData2
    );
end structural;