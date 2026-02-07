--------------------------------------------------------------------------------
-- Divide-by-3 frequency divider with 50% duty cycle
-- Output frequency = clk/3; high for 1.5 cycles, low for 1.5 cycles (equal time)
-- Uses both rising and falling edges of the input clock.
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity div_by_3_50_duty is
  port (
    ACLK    : in  std_logic;
    ARESETn : in  std_logic;   -- active-low reset
    clk_o   : out std_logic
  );
end entity div_by_3_50_duty;

architecture rtl of div_by_3_50_duty is
  constant div_n_c     : integer := 3;
  constant cnt_width_c : integer := 2;
  signal   cnt1_r      : unsigned(cnt_width_c-1 downto 0);
  signal   cnt2_r      : unsigned(cnt_width_c-1 downto 0);
  signal   clk1_r      : std_logic;
  signal   clk2_r      : std_logic;
begin

  p_rise : process (ACLK, ARESETn)
  begin
    if ARESETn = '0' then
      cnt1_r <= (others => '0');
      clk1_r <= '0';
    elsif rising_edge(ACLK) then
      if cnt1_r = div_n_c-1 then
        cnt1_r <= (others => '0');
        clk1_r <= '1';
      else
        cnt1_r <= cnt1_r + 1;
        clk1_r <= '0';
      end if;
    end if;
  end process p_rise;

  p_fall : process (ACLK, ARESETn)
  begin
    if ARESETn = '0' then
      clk2_r <= '0';
      cnt2_r <= (others =>'0');
    elsif falling_edge(ACLK) then
      if cnt2_r = div_n_c - 1 then
        cnt2_r <= (others=>'0');
        clk2_r <= '1';
      else
        cnt2_r <= cnt2_r + 1;
        clk2_r <= '0';
      end if;
    end if;
  end process p_fall;

  clk_o <= clk1_r or clk2_r;

end architecture rtl;
