--------------------------------------------------------------------------------
-- Divide-by-3 frequency divider with 50% duty cycle
-- Output frequency = clk/3; high for 1.5 cycles, low for 1.5 cycles (equal time)
-- Uses both rising and falling edges of the input clock.
--------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity div_by_n_50_duty is
  generic(
    even_div_g : boolean := true;  -- true for even division, false for odd division
    n_g        : integer := 1; -- div 2*n_g when even_div_g is true. div 2*n_g + 1 when even_div_g is false
    cnt_width_g: integer := 2
    );
  port (
    ACLK    : in  std_logic;
    ARESETn : in  std_logic;   -- active-low reset
    clk_o   : out std_logic
  );
end entity div_by_n_50_duty;

architecture rtl of div_by_n_50_duty is
  constant cnt_width_c : integer := cnt_width_g;  -- Division
  constant n_c         : integer := n_g;
  constant div_eve_c   : integer := 2 * n_c;  -- For even division, count to 2*n
  constant div_odd_c   : integer := 2 * n_c + 1;  -- For odd division,

  signal   cnt1_r      : unsigned(cnt_width_c-1 downto 0);
  signal   cnt2_r      : unsigned(cnt_width_c-1 downto 0);
  signal   clk1_r      : std_logic;
  signal   clk2_r      : std_logic;
begin

g_odd_div: if not even_div_g generate
  p_rise : process (ACLK, ARESETn)
  begin
    if ARESETn = '0' then
      cnt1_r <= (others => '0');
      clk1_r <= '0';
    elsif rising_edge(ACLK) then
      if cnt1_r = div_odd_c - 1 then
        cnt1_r <= (others => '0');
      else
        cnt1_r <= cnt1_r + 1;
      end if;
      if cnt1_r < n_c then
        clk1_r <= '1';  -- High for first half of the count, low for second half
      else
        clk1_r <= '0';
      end if;
    end if;
  end process p_rise;


  p_fall : process (ACLK, ARESETn)
  begin
    if ARESETn = '0' then
      cnt2_r <= (others =>'0');
      clk2_r <= '0';
    elsif falling_edge(ACLK) then
      if cnt2_r = div_odd_c - 1 then
        cnt2_r <= (others=>'0');
      else
        cnt2_r <= cnt2_r + 1;
      end if;

      if cnt2_r < n_c then
        clk2_r <= '1';  -- High for first half of the count, low for second half
      else
        clk2_r <= '0';
      end if;

    end if;
  end process p_fall;
  clk_o <= clk1_r or clk2_r;  -- Output is high if either process sets it high
end generate g_odd_div;

g_even_div: if even_div_g generate
    p_cnt : process (ACLK, ARESETn)
    begin
      if ARESETn = '0' then
        cnt1_r <= (others => '0');
        clk1_r <= '0';
      elsif rising_edge(ACLK) then
        if cnt1_r = n_c - 1 then
          cnt1_r <= (others => '0');
          clk1_r <= not clk1_r;  -- Toggle on half count for even division
        else
          cnt1_r <= cnt1_r + 1;
        end if;
      end if;
    end process p_cnt;
    clk_o <= clk1_r;  -- Output is just the toggled clock for even division
end generate g_even_div;

end architecture rtl;
