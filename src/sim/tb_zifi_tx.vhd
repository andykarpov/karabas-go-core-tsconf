-- tb_zifi_tx: the EVO RS-232 transmitter of zifi.vhd into the port queue of kg_mcu2
-- (kg_l2_port: 32 bytes, a byte written while it is full is dropped). The Z80 writes N bytes
-- to #F8EF as rsemu.asm of the RS-232 vDOS does: poll LSR (#FDEF) bit 5, then OUT. The mcu
-- takes a byte from the queue every DRAIN clocks (much slower than the Z80). Every byte must
-- come out, in order. WIRED = false: the queue full flag not connected (the bug, bytes lost).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_zifi_tx is
generic (N : integer := 600; DRAIN : integer := 300; WIRED : boolean := true);
end tb_zifi_tx;

architecture sim of tb_zifi_tx is
	signal clk : std_logic := '0';
	signal reset : std_logic := '1';
	signal a : std_logic_vector(15 downto 0) := (others => '0');
	signal di, do_bus, tx_data : std_logic_vector(7 downto 0);
	signal iorq_n, rd_n, wr_n : std_logic := '1';
	signal tx_wr, q_full, full_in : std_logic := '0';
	type q_t is array (0 to 31) of std_logic_vector(7 downto 0);
	signal q : q_t;
	signal q_cnt : integer range 0 to 32 := 0;
	signal q_rp, q_wp : integer range 0 to 31 := 0;
	signal got, lost : integer := 0;
	signal errors : integer := 0;
	signal done : boolean := false;
begin
	clk <= not clk after 17.8 ns when not done;   -- 28 MHz
	q_full <= '1' when q_cnt = 32 else '0';
	full_in <= q_full when WIRED else '0';

	dut: entity work.zifi port map (
		CLK => clk, RESET => reset, DS80 => '0',
		A => a, DI => di, DO => do_bus, IORQ_N => iorq_n, RD_N => rd_n, WR_N => wr_n,
		ZIFI_OE_N => open, ENABLED => open,
		USB_UART_RX_DATA => x"00", USB_UART_RX_IDX => x"00",
		USB_UART_TX_DATA => tx_data, USB_UART_TX_WR => tx_wr, USB_UART_TX_FULL => full_in,
		USB_UART_TX_MODE => open, USB_UART_DLL => open, USB_UART_DLM => open,
		USB_UART_DLL_WR => open, USB_UART_DLM_WR => open,
		UART_RX => '1', UART_TX => open, UART_CTS => open);

	-- the port queue of kg_mcu2 and the mcu reading it
	process (clk)
		variable t : integer := 0;
		variable c : integer;
		variable expect : integer := 0;
	begin
		if rising_edge(clk) then
			c := q_cnt;
			if tx_wr = '1' then
				if c < 32 then q(q_wp) <= tx_data; q_wp <= (q_wp + 1) mod 32; c := c + 1;
				else lost <= lost + 1; end if;
			end if;
			t := t + 1;
			if t >= DRAIN and q_cnt > 0 then
				t := 0;
				if to_integer(unsigned(q(q_rp))) /= expect mod 256 then
					errors <= errors + 1;
					expect := to_integer(unsigned(q(q_rp)));
				end if;
				expect := expect + 1;
				q_rp <= (q_rp + 1) mod 32; c := c - 1;
				got <= got + 1;
			end if;
			q_cnt <= c;
		end if;
	end process;

	-- the Z80 (3.5 MHz: a bus cycle of 4 T = 32 clocks of 28 MHz)
	process
		procedure io(addr : std_logic_vector(15 downto 0); wr : boolean; d : std_logic_vector(7 downto 0)) is
		begin
			a <= addr; di <= d;
			wait for 8 * 35.6 ns;
			iorq_n <= '0';
			if wr then wr_n <= '0'; else rd_n <= '0'; end if;
			wait for 16 * 35.6 ns;
			iorq_n <= '1'; wr_n <= '1'; rd_n <= '1';
			wait for 8 * 35.6 ns;
		end procedure;
		variable lsr : std_logic_vector(7 downto 0);
	begin
		wait for 1 us; reset <= '0'; wait for 1 us;
		for i in 0 to N - 1 loop
			loop
				a <= x"FDEF"; wait for 8 * 35.6 ns;
				iorq_n <= '0'; rd_n <= '0'; wait for 14 * 35.6 ns;
				lsr := do_bus;
				wait for 2 * 35.6 ns; iorq_n <= '1'; rd_n <= '1'; wait for 8 * 35.6 ns;
				exit when lsr(5) = '1';
			end loop;
			io(x"F8EF", true, std_logic_vector(to_unsigned(i mod 256, 8)));
		end loop;
		wait until got + lost >= N for 100 ms;
		wait for 1 us;
		report "tb_zifi_tx: sent " & integer'image(N) & ", received " & integer'image(got)
			& ", dropped at the queue " & integer'image(lost) & ", out of order " & integer'image(errors);
		if got = N and lost = 0 and errors = 0 then
			report "tb_zifi_tx: 0 errors";
		else
			report "tb_zifi_tx: " & integer'image(N - got + errors) & " errors";
		end if;
		done <= true;
		wait;
	end process;
end sim;
