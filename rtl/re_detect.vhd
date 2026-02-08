--rising_edge_detector
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity re_detect is
  port (
    ACLK      : in  std_logic;
    ARESETn   : in  std_logic;
    data_i    : in  std_logic;
    re_o      : out std_logic
  );
end re_detect;

architecture rtl of re_detect is

  signal data_r  : std_logic;
begin

  process(ACLK, ARESETn)
  begin
    if ARESETn = '0' then
      data_r <= '0';
    elsif rising_edge(ACLK) then
      data_r <= data_i;
    end if;
  end process;

  re_o <= '1' when (data_i = '1' and data_r = '0') else '0';

end rtl;
