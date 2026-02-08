--------------------------------------------------------------------------------
-- Divide-by-3 frequency divider
-- Output frequency = clk / 3, duty cycle ~33% (high for 1 cycle, low for 2)
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity div_by_3 is
  port (
    ACLK     : in  std_logic;
    ARESETn   : in  std_logic;   -- active-low reset
    clk_o : out std_logic
  );
end entity div_by_3;

architecture rtl of div_by_3 is
  signal cnt_r  : unsigned(1 downto 0);  -- 0, 1, 2
  signal clk_r  : std_logic;
begin
  clk_o <= clk_r;

  process (ACLK, ARESETn)
  begin
    if ARESETn = '0' then
      cnt_r  <= (others => '0');
      clk_r  <= '0';
    elsif rising_edge(ACLK) then
      if cnt_r = 2 then
        cnt_r <= (others => '0');
      else
        cnt_r <= cnt_r + 1;
      end if;
      -- Output high for one cycle (when cnt_r = 0)
      if cnt_r = 0 then
        clk_r <= '1';
      else
        clk_r <= '0';
      end if;
    end if;
  end process;
end architecture rtl;
