--------------------------------------------------------------------------------
-- Testbench for top (frequency divider + sync + filter chain)
-- Clock: 1 MHz. Inputs a_i, b_i, c_i each stay high for 200 us.
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_top is
end entity tb_top;

architecture bench of tb_top is
  constant CLK_PERIOD : time := 1 us;  -- 1 MHz

  signal ACLK    : std_logic := '0';
  signal ARESETn : std_logic := '0';
  signal a_i     : std_logic := '0';
  signal b_i     : std_logic := '0';
  signal c_i     : std_logic := '0';
  signal a_o     : std_logic;
  signal b_o     : std_logic;
  signal c_o     : std_logic;

begin
  dut : entity work.top
    port map (
      ACLK    => ACLK,
      ARESETn => ARESETn,
      a_i     => a_i,
      b_i     => b_i,
      c_i     => c_i,
      a_o     => a_o,
      b_o     => b_o,
      c_o     => c_o
    );

  -- 1 MHz clock
  ACLK <= not ACLK after CLK_PERIOD / 2;

  stimulus : process
  begin
    ARESETn <= '0';
    a_i     <= '0';
    b_i     <= '0';
    c_i     <= '0';
    wait for 1 * CLK_PERIOD;

    ARESETn <= '1';
    wait for 20 * CLK_PERIOD;

    -- a_i high for 200 us
    a_i <= '1';
    wait for 200 us;
    a_i <= '0';
    wait for 4 us;

    -- b_i high for 200 us
    b_i <= '1';
    wait for 200 us;
    b_i <= '0';
    wait for 4 us;

    -- c_i high for 200 us
    c_i <= '1';
    wait for 200 us;
    c_i <= '0';
    wait for 4 us;

    -- Optional: all three high for 200 us
    a_i <= '1';
    b_i <= '1';
    c_i <= '1';
    wait for 200 us;
    a_i <= '0';
    b_i <= '0';
    c_i <= '0';
    wait for 100 us;

    wait;
  end process stimulus;
end architecture bench;
