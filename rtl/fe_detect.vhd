--falling_edge detector
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity fe_detect is
    port (
        ACLK      : in  std_logic;
        ARESETn   : in  std_logic;
        data_i    : in  std_logic;
        fe_o      : out std_logic
    );
end fe_detect;

architecture rtl of fe_detect is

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

    fe_o <= '1' when (data_i = '0' and data_r = '1') else '0';

end rtl;
