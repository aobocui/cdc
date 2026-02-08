-- -----------------------------------------------------------------------------
-- Block diagram (ASCII):
--
--                         ACLK, ARESETn
--                                |
--                                v
--                    +-----------------------+
--                    |   div_by_n_50_duty    |
--                    |   (n=10 -> 50 kHz,    |
--                    |    20 us period)      |
--                    +-----------+-----------+
--                                |
--                         clk_div (to sync/re_detect/filter)
--                                |
--     +--------------------------+--------------------------+
--     |                          |                          |
--   a_i                        b_i                        c_i
--     |                          |                          |
--     v                          v                          v
-- +---------+              +---------+              +---------+
-- |sync_2ff |              |sync_2ff |              |sync_2ff |
-- |clk_div  |              |clk_div  |              |clk_div  |
-- +----+----+              +----+----+              +----+----+
--     | a_sync                 | b_sync                 | c_sync
--     v                        v                        v
-- +---------+              +---------+              +---------+
-- |re_detect|              |re_detect|              |re_detect|
-- +----+----+              +----+----+              +----+----+
--     | start_cnt_a             | start_cnt_b             | start_cnt_c
--     v                         v                         v
-- +---------+              +---------+              +---------+
-- | filter  |              | filter  |              | filter  |
-- | (thr=7) |              | (thr=8) |              | (thr=4) |
-- +----+----+              +----+----+              +----+----+
--     | a_clk20                 | b_clk20                 | c_clk20
--     v                         v                         v
-- +---------+              +---------+              +---------+
-- |sync_2ff |              |sync_2ff |              |sync_2ff |
-- | ACLK    |              | ACLK    |              | ACLK    |
-- +----+----+              +----+----+              +----+----+
--     |                        |                        |
--   a_o                       b_o                     c_o
--
-- -----------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity top is
  port (
    ACLK      : in  std_logic;
    ARESETn   : in  std_logic;
    a_i       : in  std_logic; -- 150 us to filter the noise, +-20 us variation
    b_i       : in  std_logic; -- 170 us to filter the noise, +-20 us variation
    c_i       : in  std_logic; -- 80 us to filter the noise, +-20 us variation
    a_o       : out std_logic;
    b_o       : out std_logic;
    c_o       : out std_logic
  );
end top;

architecture rtl of top is

  signal a_sync  : std_logic;
  signal b_sync  : std_logic;
  signal c_sync  : std_logic;
  -- Internal signal for the divided clock
  signal clk_div : std_logic;
  --
  signal cnt_a_r : unsigned(3 downto 0) := (others => '0'); -- Counter for a_i
  signal cnt_b_r : unsigned(3 downto 0) := (others => '0'); -- Counter for b_i
  signal cnt_c_r : unsigned(3 downto 0) := (others => '0'); -- Counter for c_i
  --enable signals for counters
  signal start_cnt_a    : std_logic;
  signal start_cnt_b    : std_logic;
  signal start_cnt_c    : std_logic;
  -- Filter outputs (clk_div domain), re-synced to ACLK
  signal a_clk20        : std_logic;
  signal b_clk20        : std_logic;
  signal c_clk20        : std_logic;

begin
  -- Instantiate a clock divider to generate a slower clock with a period of 20 us.
  -- Assuming ACLK is much faster than 1MHz, we can divide it down to 50 kHz (20 us period).
  -- For example, if ACLK is 100 MHz, we need to divide it by 2000 to get 50 kHz.
  i_clk_div : entity work.div_by_n_50_duty
    generic map (
      even_div_g  => true,  -- Even division for 50% duty cycle
      n_g         => 10,    --div 20 for 50 kHz from 1MHz
      cnt_width_g => 4     -- Enough bits to count to 10
    )
    port map (
      ACLK     => ACLK,
      ARESETn  => ARESETn,
      clk_o  => clk_div
    );

  -- Instantiate 2-flop synchronizers for each input signal
  i_sync_a : entity work.sync_2ff
    port map (
      ACLK_DST => clk_div,
      ARESETn  => ARESETn,
      data_i   => a_i,
      data_o   => a_sync
    );

  i_sync_b : entity work.sync_2ff
    port map (
      ACLK_DST => clk_div,
      ARESETn  => ARESETn,
      data_i   => b_i,
      data_o   => b_sync
    );

  i_sync_c : entity work.sync_2ff
    port map (
      ACLK_DST => clk_div,
      ARESETn  => ARESETn,
      data_i   => c_i,
      data_o   => c_sync
    );
  -- Instantiate rising edge detectors for each synchronized signal
  -- This is the start pulse for counter
  i_re_a : entity work.re_detect
    port map (
      ACLK    => clk_div,
      ARESETn => ARESETn,
      data_i  => a_sync,
      re_o    => start_cnt_a
    );

  i_re_b : entity work.re_detect
    port map (
      ACLK    => clk_div,
      ARESETn => ARESETn,
      data_i  => b_sync,
      re_o    => start_cnt_b
    );

  i_re_c : entity work.re_detect
    port map (
      ACLK    => clk_div,
      ARESETn => ARESETn,
      data_i  => c_sync,
      re_o    => start_cnt_c
    );
  i_filter_a : entity work.filter
    generic map (
      cnt_width_g => 3, -- Width of the counter
      cnt_thres_g => 7  -- Threshold for consecutive 1's (150 us / 20 us = 7.5)
    )
    port map (
      ACLK         => clk_div,
      ARESETn      => ARESETn,
      data_i       => a_sync,
      start_cnt_i  => start_cnt_a,
      data_o       => a_clk20
    );
  i_filter_b : entity work.filter
    generic map (
      cnt_width_g => 4, -- Width of the counter
      cnt_thres_g => 8  -- Threshold for consecutive 1's (170 us / 20 us = 8.5)
    )
    port map (
      ACLK         => clk_div,
      ARESETn      => ARESETn,
      data_i       => b_sync,
      start_cnt_i  => start_cnt_b,
      data_o       => b_clk20
    );
  i_filter_c : entity work.filter
    generic map (
      cnt_width_g => 3, -- Width of the counter
      cnt_thres_g => 4  -- Threshold for consecutive 1's (80 us / 20 us = 4)
    )
    port map (
      ACLK         => clk_div,
      ARESETn      => ARESETn,
      data_i       => c_sync,
      start_cnt_i  => start_cnt_c,
      data_o       => c_clk20
    );
    i_sync_ACLK_a : entity work.sync_2ff
    port map (
      ACLK_DST => ACLK,
      ARESETn  => ARESETn,
      data_i   => a_clk20,
      data_o   => a_o
    );
    i_sync_ACLK_b : entity work.sync_2ff
    port map (
      ACLK_DST => ACLK,
      ARESETn  => ARESETn,
      data_i   => b_clk20,
      data_o   => b_o
    );
    i_sync_ACLK_c : entity work.sync_2ff
    port map (
      ACLK_DST => ACLK,
      ARESETn  => ARESETn,
      data_i   => c_clk20,
      data_o   => c_o
    );

end rtl;
