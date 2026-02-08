-- filter the noise by counting the number of consecutive 1's
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity filter is
  generic (
    cnt_width_g   : integer := 3; -- Width of the counter
    cnt_thres_g   : integer := 7
  );
  port (
    ACLK      : in  std_logic;
    ARESETn   : in  std_logic;
    data_i    : in  std_logic;
    start_cnt_i    : in  std_logic; -- Enable signal for counting
    data_o    : out std_logic
  );
end filter;

architecture rtl of filter is
  constant cnt_thres_c : unsigned(cnt_width_g-1 downto 0) := to_unsigned(cnt_thres_g, cnt_width_g); -- Threshold for consecutive 1's
  signal cnt_r : unsigned(cnt_width_g-1 downto 0) := (others => '0'); -- Counter for consecutive 1's
  signal data_r : std_logic; -- Registered input data
  signal start_r : std_logic;
begin
  process(ACLK, ARESETn)
  begin
    if ARESETn = '0' then
      cnt_r <= (others => '0');
      data_r <= '0';
      start_r <= '0';
    elsif rising_edge(ACLK) then
      data_r <= data_i; -- Register the input data
      if start_cnt_i = '1' then
        start_r <= '1'; --Start counting when enable is high
      end if;

      if start_r = '1' then
        cnt_r <= cnt_r + 1;
        if data_r = '0' then
          start_r <= '0'; -- Stop counting if input is 0
          cnt_r <= (others => '0'); -- Reset counter if input is 0
        end if;
      end if;
    end if;
  end process;

  -- Output is 1 if the count of consecutive 1's reaches the threshold, otherwise 0
  data_o <= data_r when (cnt_r >= cnt_thres_c) else '0';

end rtl;
