# Karabas Go TS-Conf Core

A famous ZX-Evolution TS-Conf core ported to the Karabas Go hardware.

## What's done:

- Z80 CPU: [z80-silicon](https://github.com/dr-Titus/z80-silicon-rtl) (the NMOS Z80 reconstructed from its transistor netlist: exact INT timing, undocumented flags and MEMPTR, OUT (C),0), in the machine and in the General Sound
- Real floppy support on Go (the VG93 model of the Profi core)
- Real CF card support (Nemo IDE)
- VDAC2 (FT812)
- VDAC32 (FT812 + ESP32-S3 on Mini rev.G)
- RGB 8-8-8
- USB Keyboard (with zx-evo ps/2 keybuffer emulation) 
- USB mouse
- 2x Joysticks support (selectable via OSD)
- Turbosound (2x AY / YM; the FM part of TS-FM is removed)
- OPL4 (ZXM-MoonSound: FM + wavetable, ports #C4..#C7 / #7E / #7F, 2 MB sample RAM); the YRW801 ROM is loaded from the SD card: put it as `/tsconf/yrw801.rom`
- General Sound (2 MB)
- SAA1099 and OPL2 (YM3812) are removed to fit the OPL4
- GS / OPL4 output filter in the OSD (off / linear / linear + low-pass)
- OPL4 interpolation in the OSD (on by default): the samples and the FM output interpolated linearly, as in openMSX
- Tape monitor in the OSD (off / in / out / both): the tape input and the tape output (MIC) heard in the mix
- MIDI (Dream SAM2695)
- Soundrive (4x covox)
- ZiFi (ESP8266)
- RS232 over USB (ZXEvo + ZiFi standards supported), on the core serial port of the board (the second USB serial port, `/dev/serial/by-id/usb-Karabas_Go_<serial>-if02` on Linux)
- RTC (with read/write support)
- Karabas Notebook: the picture on the laptop panel (960 x 720 of 1024 x 768) and on HDMI, the FT812 on HDMI only, no CF card; not tried on hardware yet
- OSD Menu by Win+ESC to change some settings

