--------------------------------------------------------------------------------
-- Testbench for divide-by-3 with 50% duty cycle
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_div_by_3_50_duty is
end entity tb_div_by_3_50_duty;

architecture bench of tb_div_by_3_50_duty is
  constant CLK_PERIOD : time := 10 ns;  -- 100 MHz

  signal ACLK    : std_logic := '0';
  signal ARESETn : std_logic := '0';
  signal clk_o   : std_logic;

  component div_by_3_50_duty is
    port (
      ACLK    : in  std_logic;
      ARESETn : in  std_logic;
      clk_o   : out std_logic
    );
  end component div_by_3_50_duty;
begin
  uut : div_by_3_50_duty
    port map (
      ACLK    => ACLK,
      ARESETn => ARESETn,
      clk_o   => clk_o
    );

  -- Clock generation
  ACLK <= not ACLK after CLK_PERIOD / 2;

  -- Stimulus
  stimulus : process
  begin
    ARESETn <= '0';
    wait for 5 * CLK_PERIOD;
    ARESETn <= '1';
    wait for 30 * CLK_PERIOD;  -- Observe several divide-by-3 periods

  end process stimulus;
end architecture bench;
