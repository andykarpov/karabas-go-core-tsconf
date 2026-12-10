-- kg_fifo (modules/rtl/mem/kg_fifo.v) in VHDL for ghdl: the same behaviour (rd takes the
-- oldest word into dout in the next clock, rd while empty / wr while full do nothing).
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity kg_fifo is
generic (DW : integer := 8; AW : integer := 8);
port (
	clk   : in std_logic;
	reset : in std_logic;
	wr    : in std_logic;
	din   : in std_logic_vector(DW-1 downto 0);
	full  : out std_logic;
	rd    : in std_logic;
	dout  : out std_logic_vector(DW-1 downto 0) := (others => '0');
	empty : out std_logic;
	count : out std_logic_vector(AW downto 0)
);
end kg_fifo;

architecture sim of kg_fifo is
	type mem_t is array (0 to 2**AW-1) of std_logic_vector(DW-1 downto 0);
	signal mem : mem_t;
	signal rp, wp : unsigned(AW-1 downto 0) := (others => '0');
	signal cnt : unsigned(AW downto 0) := (others => '0');
	signal do_rd, do_wr : std_logic;
begin
	empty <= '1' when cnt = 0 else '0';
	full <= cnt(AW);
	count <= std_logic_vector(cnt);
	do_rd <= '1' when rd = '1' and cnt /= 0 else '0';
	do_wr <= '1' when wr = '1' and cnt(AW) = '0' else '0';
	process (clk) begin
		if rising_edge(clk) then
			if do_wr = '1' then mem(to_integer(wp)) <= din; end if;
			if do_rd = '1' then dout <= mem(to_integer(rp)); end if;
		end if;
	end process;
	process (clk, reset) begin
		if reset = '1' then
			rp <= (others => '0'); wp <= (others => '0'); cnt <= (others => '0');
		elsif rising_edge(clk) then
			if do_wr = '1' then wp <= wp + 1; end if;
			if do_rd = '1' then rp <= rp + 1; end if;
			if do_wr = '1' and do_rd = '0' then cnt <= cnt + 1;
			elsif do_rd = '1' and do_wr = '0' then cnt <= cnt - 1; end if;
		end if;
	end process;
end sim;
