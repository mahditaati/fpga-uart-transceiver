# FPGA UART Transceiver

[![build](https://github.com/mahditaati/fpga-uart-transceiver/actions/workflows/build.yml/badge.svg)](https://github.com/mahditaati/fpga-uart-transceiver/actions/workflows/build.yml)

An 8-bit UART transmitter and receiver in Verilog for the Terasic DE1 board (Cyclone II EP2C20).
Pressing a button sends the byte set on the switches, and the receiver shows the byte it gets on
the red LEDs. The serial line can loop back inside the FPGA, or go to a PC through the board's
RS-232 port at 115200 baud.
It started as a lab of the Digital Logic Laboratory course at the University of Tehran (Fall 2026).

## How it works

Frame: the line is 1 when idle, then a start bit (0), 8 data bits (LSB first) and a stop bit (1).
No parity.

```text
KEY[1] -> Debouncer -> OnePulser -> Transmitter ---------+----------> UART_TXD
                                         ^               | ser
CLOCK_50 -> Freq_Divider -> clk_Slow ----+               v
                                              RX_SEL: 0 = ser, 1 = UART_RXD
                                                         |
CLOCK_50 ------------------------------------------> Receiver -> LEDR[7:0]
```

- **Transmitter** runs on `clk_Slow = CLOCK_50 / DIV` and sends one bit per clock. Its controller
  (IDLE, LOAD, SEND) loads the 10-bit frame into a shift register once and shifts it out to the
  right, filling the MSB with 1 so the line goes back to idle. A counter stops it after 10 bits.
- **Receiver** runs on the 50 MHz clock. After the falling edge it waits half a bit
  (CounterHalf) and checks that the start bit is still 0, then samples the line every full bit
  (CounterFull) for the 8 data bits (CounterData), checks the stop bit and gives a one-clock
  `ready`. A short glitch or a bad stop bit is ignored.
- **OnePulser** gives exactly one `valid` pulse per press. The **Debouncer** in front of it waits
  until the button has been stable for 10 ms, so a bouncing button sends only once.
- Reset is released on a clock edge, and `UART_RXD` and the RX_SEL switch go through two
  flip-flops before they are used, because they are not synchronous to the clock.
- Both controllers are written in Huffman style (one combinational block, one state register).

`DIV` is the number of 50 MHz clocks in one bit. The lab used `DIV = 12` (4.17 Mbit/s, loopback
only). The board build uses `DIV = 434`: 50 MHz / 434 = 115207 baud, 0.006% from 115200.

## On the board

| Control | Pin | Use |
|---|---|---|
| KEY0 | R22 | reset |
| KEY1 | R21 | send the byte on SW7..SW0 |
| SW7..SW0 | | data |
| SW9 | L2 | receiver input: down = loopback, up = from the PC |
| LEDR7..LEDR0 | | received byte |
| LEDG0 | U22 | byte received (stays on until the next send) |
| LEDG1 | U21 | send button pressed |
| LEDG2 | V22 | reset button pressed |
| UART_TXD | G12 | RS-232 out |
| UART_RXD | F14 | RS-232 in |

All pins are in `UART.qsf` (and in `UART_pins.tcl`).

### Talking to a PC

Connect the board's DB9 port to the PC with a USB to RS-232 cable and open a serial terminal at
115200 baud, 8 data bits, no parity, 1 stop bit, no flow control. On macOS for example:

```bash
screen /dev/tty.usbserial-* 115200
```

- Set the switches and press KEY1: the character shows up in the terminal
  (SW = `0100 1000` gives `H`).
- Put SW9 up and type a key: its ASCII code shows up on the red LEDs.

## Simulation

Needs Icarus Verilog, and Verilator for the lint check.

```bash
make test
make lint
```

| Testbench | Checks |
|---|---|
| `OnePulser_tb` | short, long and bouncing presses give one pulse each |
| `Freq_Divider_tb` | output period is 12 clocks |
| `Debouncer_tb` | bounces on press and release give one clean edge each |
| `Transmitter_tb` | 8 frames, `got` = 34a 202 300 200 3fe 278 224 38c |
| `Receiver_tb` | 8 bytes, a glitch and a bad stop bit are rejected |
| `UART_tb` | whole design in loopback with `DIV = 12`, button with bounces |
| `UART_PC_tb` | whole design with `DIV = 434` against a PC model at exactly 115200 baud, both ways |

In ModelSim, open the Transcript window and run:

```text
cd <path>/fpga-uart-transceiver/do
do run_all.do
```

Transmitter, 8 frames (same as the lab's sample waveform):

![transmitter waveform](docs/transmitter-wave.png)

PC link: four bytes from the switches to the PC, then four bytes from the PC to the LEDs:

![PC link waveform](docs/pc-link-wave.png)

## Build for the board

Quartus II 13.0 SP1 (the last version that supports Cyclone II): open `UART.qpf` and compile.
If you change `DIV` in `src/UART.v`, change `-divide_by` in `UART.sdc` too.

Program the board with the Quartus Programmer (USB-Blaster). From macOS it also works with
openFPGALoader: in the Quartus Programmer make an SVF file from `output_files/UART.sof`, then

```bash
fpga/program_mac.sh UART.svf
```

## Files

```text
src/UART.v              top level for the DE1
src/Transmitter.v       TX_Controller + CounterData + TX_ShiftRegister + output mux
src/Receiver.v          RX_Controller + CounterHalf + CounterFull + CounterData + RX_ShiftRegister
src/OnePulser.v         one pulse per button press
src/Debouncer.v         button debouncer
src/Freq_Divider.v      clk_Slow = CLOCK_50 / DIV
src/Counter.v           modulo-N counter used by both sides
tb/                     testbenches
do/                     ModelSim scripts
UART.qpf, UART.qsf      Quartus project and pins
UART.sdc                timing constraints
fpga/program_mac.sh     programming from macOS
```

## License

MIT, see `LICENSE`.
