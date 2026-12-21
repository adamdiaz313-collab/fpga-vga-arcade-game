library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_vga_sync is
end entity;

architecture bench of tb_vga_sync is
    function bit_to_logic(condition : boolean) return std_logic is
    begin
        if condition then return '1'; end if;
        return '0';
    end function;
    signal clk, reset, hsync, vsync, active, tick : std_logic := '0';
    signal x, y : std_logic_vector(9 downto 0);
begin
    clk <= not clk after 5 ns;
    dut : entity work.vga_sync
        port map (clk => clk, reset => reset, hsync => hsync, vsync => vsync,
                  comp_sync => open, video_on => active, p_tick => tick,
                  pixel_x => x, pixel_y => y);

    process
        variable col, row : natural;
    begin
        reset <= '1';
        wait for 20 ns;
        assert unsigned(x) = 0 and unsigned(y) = 0 report "Reset failed" severity failure;
        reset <= '0';
        -- Sample immediately before the counter update, including the first
        -- pixel of the next frame. The sync pipeline has settled by tick.
        for pixel in 0 to 800 * 524 loop
            for cycle in 1 to 4 loop
                wait until rising_edge(clk);
                assert tick = bit_to_logic(cycle = 4)
                    report "Pixel enable period" severity failure;
            end loop;
            col := pixel mod 800;
            row := (pixel / 800) mod 524;
            assert unsigned(x) = col and unsigned(y) = row
                report "Raster position" severity failure;
            assert active = bit_to_logic(col < 640 and row < 480)
                report "Active video" severity failure;
            assert hsync = bit_to_logic(col >= 656 and col < 752)
                report "Horizontal sync" severity failure;
            assert vsync = bit_to_logic(row >= 491 and row < 493)
                report "Vertical sync" severity failure;
        end loop;
        report "VGA frame and wrap verified";
        std.env.finish;
        wait;
    end process;
end architecture;
