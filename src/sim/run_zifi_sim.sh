#!/bin/bash
# tb_zifi_tx (ghdl, seconds): the RS-232 transmitter of zifi.vhd waits for the port queue of
# kg_mcu2 (USB_UART_TX_FULL); the Z80 polls LSR bit 5 as the RS-232 vDOS of TR-DOS Mounter.
# Then the same with the full flag not connected: bytes are lost (the bug of 26112801).
set -e
cd "$(dirname "$0")"
mkdir -p build/zifi
W=build/zifi
ghdl -a --std=08 -fsynopsys --workdir=$W kg_fifo_model.vhd ../rtl/uart/uart_rx.vhd ../rtl/uart/uart_tx.vhd ../rtl/uart/zifi.vhd tb_zifi_tx.vhd
R="ghdl --elab-run --std=08 -fsynopsys --workdir=$W tb_zifi_tx"
$R 2>&1 | grep -o 'tb_zifi_tx:.*'
echo "-- without the full flag (expect bytes dropped):"
$R -gWIRED=false 2>&1 | grep -o 'tb_zifi_tx:.*' | head -1
