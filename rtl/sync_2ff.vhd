-- 2-Flop Synchronizer
-- Standard 2-flop synchronizer for single-bit CDC signals

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sync_2ff is
  port (
    ACLK_DST  : in  std_logic;
    ARESETn   : in  std_logic;
    data_i    : in  std_logic;
    data_o    : out std_logic
  );
end sync_2ff;

architecture rtl of sync_2ff is

  signal sync1_r : std_logic;
  signal sync2_r : std_logic;

begin

  process(ACLK_DST, ARESETn)
  begin
    if ARESETn = '0' then
      sync1_r <= '0';
      sync2_r <= '0';
    elsif rising_edge(ACLK_DST) then
      sync1_r <= data_i;
      sync2_r <= sync1_r;
    end if;
  end process;

  data_o <= sync2_r;

end rtl;
