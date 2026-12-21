-- vga_sync_Diaz.vhd
-- ================================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vga_sync is
    port(
        clk, reset       : in  std_logic;
        hsync, vsync     : out std_logic;
        comp_sync        : out std_logic;
        video_on, p_tick : out std_logic;
        pixel_x, pixel_y : out std_logic_vector(9 downto 0)
    );
end vga_sync;

architecture arch of vga_sync is

    --------------------------------------------------------------------
    -- VGA TIMING
    -- Search phrase: VGA TIMING
    -- Standard 640x480 VGA timing constants.
    --------------------------------------------------------------------
    constant HD : integer := 640;
    constant HF : integer := 16;
    constant HB : integer := 48;
    constant HR : integer := 96;

    constant VD : integer := 480;
    constant VF : integer := 11;
    constant VB : integer := 31;
    constant VR : integer := 2;

    --------------------------------------------------------------------
    -- VGA INTERNAL REGISTERS
    -- Search phrase: VGA INTERNAL REGISTERS
    --------------------------------------------------------------------
    signal clk_div_reg, clk_div_next : unsigned(1 downto 0);
    signal v_cnt_reg, v_cnt_next     : unsigned(9 downto 0);
    signal h_cnt_reg, h_cnt_next     : unsigned(9 downto 0);

    signal v_sync_reg, h_sync_reg : std_logic;
    signal v_sync_next, h_sync_next : std_logic;
    signal h_sync_delay1_reg, h_sync_delay2_reg : std_logic;
    signal h_sync_delay1_next, h_sync_delay2_next : std_logic;
    signal v_sync_delay1_reg, v_sync_delay2_reg : std_logic;
    signal v_sync_delay1_next, v_sync_delay2_next : std_logic;

    signal h_end, v_end, pixel_tick : std_logic;

begin

    --------------------------------------------------------------------
    -- VGA REGISTER PROCESS
    -- Search phrase: VGA REGISTER PROCESS
    --------------------------------------------------------------------
    process(clk, reset)
    begin
        if reset = '1' then
            clk_div_reg       <= to_unsigned(0, 2);
            v_cnt_reg         <= (others => '0');
            h_cnt_reg         <= (others => '0');
            v_sync_reg        <= '0';
            h_sync_reg        <= '0';
            v_sync_delay1_reg <= '0';
            h_sync_delay1_reg <= '0';
            v_sync_delay2_reg <= '0';
            h_sync_delay2_reg <= '0';
        elsif rising_edge(clk) then
            clk_div_reg       <= clk_div_next;
            v_cnt_reg         <= v_cnt_next;
            h_cnt_reg         <= h_cnt_next;
            v_sync_reg        <= v_sync_next;
            h_sync_reg        <= h_sync_next;
            v_sync_delay1_reg <= v_sync_delay1_next;
            h_sync_delay1_reg <= h_sync_delay1_next;
            v_sync_delay2_reg <= v_sync_delay2_next;
            h_sync_delay2_reg <= h_sync_delay2_next;
        end if;
    end process;

    --------------------------------------------------------------------
    -- PIXEL CLOCK
    -- Search phrase: PIXEL CLOCK
    --------------------------------------------------------------------
    v_sync_delay1_next <= v_sync_reg;
    h_sync_delay1_next <= h_sync_reg;
    v_sync_delay2_next <= v_sync_delay1_reg;
    h_sync_delay2_next <= h_sync_delay1_reg;

    clk_div_next <= clk_div_reg + 1;
    pixel_tick <= '1' when clk_div_reg = to_unsigned(3, 2) else '0';

    --------------------------------------------------------------------
    -- END DETECTION
    -- Search phrase: END DETECTION
    --------------------------------------------------------------------
    h_end <= '1' when h_cnt_reg = (HD + HF + HB + HR - 1) else '0';
    v_end <= '1' when v_cnt_reg = (VD + VF + VB + VR - 1) else '0';

    --------------------------------------------------------------------
    -- HORIZONTAL COUNTER
    -- Search phrase: HORIZONTAL COUNTER
    --------------------------------------------------------------------
    process(h_cnt_reg, h_end, pixel_tick)
    begin
        if pixel_tick = '1' then
            if h_end = '1' then
                h_cnt_next <= (others => '0');
            else
                h_cnt_next <= h_cnt_reg + 1;
            end if;
        else
            h_cnt_next <= h_cnt_reg;
        end if;
    end process;

    --------------------------------------------------------------------
    -- VERTICAL COUNTER
    -- Search phrase: VERTICAL COUNTER
    --------------------------------------------------------------------
    process(v_cnt_reg, h_end, v_end, pixel_tick)
    begin
        if (pixel_tick = '1' and h_end = '1') then
            if v_end = '1' then
                v_cnt_next <= (others => '0');
            else
                v_cnt_next <= v_cnt_reg + 1;
            end if;
        else
            v_cnt_next <= v_cnt_reg;
        end if;
    end process;

    --------------------------------------------------------------------
    -- SYNC SIGNAL GENERATION
    -- Search phrase: SYNC SIGNAL GENERATION
    --------------------------------------------------------------------
    h_sync_next <= '1' when (h_cnt_reg >= (HD + HF)) and
                            (h_cnt_reg <= (HD + HF + HR - 1)) else '0';

    v_sync_next <= '1' when (v_cnt_reg >= (VD + VF)) and
                            (v_cnt_reg <= (VD + VF + VR - 1)) else '0';

    video_on <= '1' when (h_cnt_reg < HD) and (v_cnt_reg < VD) else '0';

    hsync   <= h_sync_delay2_reg;
    vsync   <= v_sync_delay2_reg;
    pixel_x <= std_logic_vector(h_cnt_reg);
    pixel_y <= std_logic_vector(v_cnt_reg);
    p_tick  <= pixel_tick;

    comp_sync <= h_sync_reg xor v_sync_reg;

end arch;


