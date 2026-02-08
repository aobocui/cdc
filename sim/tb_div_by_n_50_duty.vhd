--------------------------------------------------------------------------------
-- Testbench for divide-by-3 with 50% duty cycle
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_div_by_n_50_duty is
end entity tb_div_by_n_50_duty;

architecture bench of tb_div_by_n_50_duty is
  constant CLK_PERIOD : time := 10 ns;  -- 100 MHz

  signal ACLK    : std_logic := '0';
  signal ARESETn : std_logic := '0';
  signal clk_o   : std_logic;

  component div_by_n_50_duty is
    generic(
      even_div_g : boolean := true;  
      n_g        : integer := 1; -- div 2*n_g when even_div_g is true. div 2*n_g + 1 when even_div_g is false
      cnt_width_g: integer := 2
    );
    port (
      ACLK    : in  std_logic;
      ARESETn : in  std_logic;
      clk_o   : out std_logic
    );
  end component div_by_n_50_duty;
begin
  dut : div_by_n_50_duty
    generic map(
      even_div_g  => false,
      n_g         => 1,
      cnt_width_g => 2
    )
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
