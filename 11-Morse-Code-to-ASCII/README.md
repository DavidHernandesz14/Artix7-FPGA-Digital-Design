
# Lab 11 | FPGA Morse Code to ASCII Converter

![FPGA](https://img.shields.io/badge/FPGA-Artix--7-blue)
![Board](https://img.shields.io/badge/Board-Nexys_A7--100T-green)
![Language](https://img.shields.io/badge/Language-Verilog_HDL-orange)
![IDE](https://img.shields.io/badge/IDE-Vivado_2022.2-red)
![Memory](https://img.shields.io/badge/Memory-ROM_and_FIFO-purple)
![Verification](https://img.shields.io/badge/Verification-Self_Checking_Testbenches-yellow)

## Overview

This project extends the Morse decoder developed in Lab 10
by converting received Morse symbols into ASCII characters.

A synchronous ROM lookup table translates binary Morse
patterns into ASCII values, which are stored in a FIFO
buffer and retrieved using a pushbutton.

Decoded ASCII values are displayed in hexadecimal on the
onboard seven-segment display.

The project demonstrates memory-based decoding, FIFO
buffering, synchronous data transfers, and FPGA IP integration.

Developed collaboratively as part of ECE 3300 at Cal Poly Pomona.

---

## Technical Specifications

| Parameter | Specification |
|---|---|
| FPGA | Xilinx Artix-7 |
| Development board | Nexys A7-100T |
| FPGA device | xc7a100tcsg324-1 |
| Development environment | Vivado 2022.2 |
| System clock | 100 MHz |
| Symbol register | 5 bits |
| Symbol counter | 3 bits |
| ROM address width | 8 bits |
| ROM data width | 8 bits |
| ROM depth | 256 entries |
| ROM capacity | 2,048 bits |
| FIFO data width | 8 bits |
| FIFO configured depth | 16 entries |
| FIFO configured data capacity | 128 bits |
| FIFO implementation | Common-clock block RAM |
| FIFO IP | Xilinx FIFO Generator 13.2 |
| FIFO read mode | Standard FIFO |
| Display format | Hexadecimal ASCII |

---

## System Architecture

```mermaid
flowchart TD
    BTN["Morse Input Button"] --> DEC["Morse Decoder"]
    DEC -->|"dot / dash"| SR["5-bit Shift Register"]
    DEC -->|"Symbol Events"| CNT["3-bit Counter"]

    SR --> ADDR["ROM Address Multiplexer"]
    CNT --> ADDR
    DEC -->|"Word Gap"| ADDR

    ADDR --> ROM["256 x 8-bit Synchronous ROM"]
    ROM --> FIFO["16 x 8-bit FIFO"]

    DEC --> DELAY["Delayed Gap Signals"]
    DELAY --> CTRL["FIFO Write Control"]
    CTRL --> FIFO

    READ["Read Pushbutton"] --> FIFO
    FIFO --> DISP["Hexadecimal Seven-Segment Display"]
    FIFO --> LED["Empty Status LED"]
```

The system separates Morse signal detection, character
conversion, and character storage into independent modules.

---

## Morse Symbol Encoding

The decoder developed in Lab 10 generates dot, dash,
letter gap, and word gap signals.

- Dot is represented by binary 0.
- Dash is represented by binary 1.
- A five-bit shift register stores the received symbols.
- A three-bit counter tracks the number of symbols.
- Letter and word gaps clear the stored symbol information.

The symbol count distinguishes Morse patterns that have
identical binary values but different lengths.

---

## ROM Lookup Table

The ROM address combines the three-bit symbol count with
the five-bit Morse pattern.

```verilog
assign rom_addr = wg ? 8'hE0 :
                  {count, morse_bits};
```

### Address Organization

| Address Bits | Function |
|---|---|
| [7:5] | Number of received symbols |
| [4:0] | Binary Morse pattern |

An eight-bit address supports 256 memory locations.

The retained morse2ascii_lut.mem file contains exactly
256 hexadecimal byte values.

Alphabetical characters are encoded using lowercase ASCII.

### Example ROM Entries

| Character | Morse | ROM Address | ASCII Output |
|---|---|---|---|
| e | . | 0x20 | 0x65 |
| t | - | 0x21 | 0x74 |
| a | .- | 0x41 | 0x61 |
| m | -- | 0x43 | 0x6D |
| b | -... | 0x88 | 0x62 |
| c | -.-. | 0x8A | 0x63 |
| s | ... | 0x60 | 0x73 |
| o | --- | 0x67 | 0x6F |
| 5 | ..... | 0xA0 | 0x35 |
| 0 | ----- | 0xBF | 0x30 |
| Space | Word gap | 0xE0 | 0x20 |

These values are verified against the retained memory file.

---

## Synchronous ROM Timing

The ROM produces its output through a synchronous interface.

The retained morse_top implementation delays the letter
and word gap signals by one clock cycle to synchronize
FIFO writes with the ROM data.

```mermaid
flowchart LR
    GAP["Letter / Word Gap"] --> FF["D Flip-Flop"]
    FF --> WE["FIFO Write Enable"]
    ADDR["ROM Address"] --> ROM["Synchronous ROM"]
    ROM --> FIFO["FIFO Data Input"]
    WE --> FIFO
```

A word gap selects ROM address 0xE0, which contains the
ASCII space character.

The letter gap write is suppressed when the symbol count
is zero, avoiding an empty-letter write.

---

## FIFO Buffer

The project uses the Xilinx FIFO Generator IP instead
of implementing FIFO storage entirely in custom RTL.

### IP Configuration

| Setting | Value |
|---|---|
| IP instance | fifo_generator_0 |
| IP version | 13.2 |
| Interface | Native |
| Implementation | Common Clock Block RAM |
| Performance option | Standard FIFO |
| Input width | 8 bits |
| Output width | 8 bits |
| Input depth | 16 |
| Output depth | 16 |
| Reset | Synchronous |
| Reset data value | 0x00 |

The original XCI configuration is included in this folder.

### FIFO Interface

| Signal | Function |
|---|---|
| clk | Common read/write clock |
| srst | Synchronous reset |
| din | Incoming ASCII byte |
| dout | Retrieved ASCII byte |
| wr_en | Write enable |
| rd_en | Read enable |
| full | FIFO full indicator |
| empty | FIFO empty indicator |

### FIFO Control Logic

```verilog
assign we = reset_n & ~full &
            (lg_delayed | wg_delayed);

assign re = reset_n & ~empty & read_pulse;
```

The write-enable logic prevents writes when the FIFO is full.

The read-enable logic prevents reads when the FIFO is empty.

The empty status is connected to an onboard LED.

---

## FPGA Display

The retained application displays the retrieved ASCII byte
using two hexadecimal seven-segment digits.

| Character | ASCII Display |
|---|---|
| e | 65 |
| a | 61 |
| m | 6D |
| s | 73 |
| o | 6F |
| Space | 20 |

The display represents numerical ASCII codes rather than
rendering the literal alphabetical characters.

The top-level application includes a Morse input pushbutton,
a FIFO read pushbutton, an active-low reset, and an empty LED.

Hardware display modules and constraints are retained in Lab 10.

---

## Behavioral Simulation

Three self-checking testbenches are included.

Each testbench uses a 10 ns clock period, compares actual
outputs against expected values, and maintains an error counter.

### 1. ROM Testbench

The synch_rom_tb module performs eleven memory comparisons.

The retained testbench expects uppercase ASCII values for
letters and a space at address 0x70.

However, the retained memory file contains lowercase ASCII
and stores the space at address 0xE0.

| Address | Testbench Expected | Retained ROM |
|---|---|---|
| 0x20 | 0x45 (E) | 0x65 (e) |
| 0x41 | 0x41 (A) | 0x61 (a) |
| 0x60 | 0x53 (S) | 0x73 (s) |
| 0x70 | 0x20 (Space) | 0x73 (s) |
| 0xBF | 0x30 (0) | 0x30 (0) |

Static comparison identifies eight mismatches across
the eleven original expected values.

This indicates that the testbench and memory initialization
file correspond to different lookup table conventions.

Both original files are preserved without modification.

### 2. FIFO Testbench

The fifo_tb module writes and retrieves the ASCII sequence
HELLO followed by a space.

| Operation | Expected Data |
|---|---|
| Write / Read 1 | 0x48 (H) |
| Write / Read 2 | 0x45 (E) |
| Write / Read 3 | 0x4C (L) |
| Write / Read 4 | 0x4C (L) |
| Write / Read 5 | 0x4F (O) |
| Write / Read 6 | 0x20 (Space) |

The testbench verifies first-in, first-out ordering and
checks that the FIFO is empty after all six reads.

### 3. Integrated System Testbench

The morse_top_tb module tests Morse decoding, ROM lookup,
FIFO storage, and ASCII retrieval.

The decoder UNIT parameter is reduced to 20 for simulation.

| Test | Morse Input | Expected ASCII Bytes |
|---|---|---|
| 1 | e | 65 20 |
| 2 | m | 6D 20 |
| 3 | a | 61 20 |
| 4 | sos | 73 6F 73 20 |

The testbench forces the internal conditioned input and
read-pulse signals to bypass physical pushbutton delays.

Ten ASCII comparisons and a final FIFO-empty check
are performed.

Unlike the standalone ROM testbench, the integrated testbench
expects lowercase ASCII, consistent with the retained LUT.

These are original testbench expectations, not newly
executed simulation results.

---

## Repository Structure

```text
11-Morse-Code-to-ASCII/
|-- README.md
|-- fifo_generator_0.xci
|-- morse2ascii_lut.mem
|-- fifo_tb.v
|-- morse_top_tb.v
`-- synch_rom_tb.v
```

| File | Description |
|---|---|
| [fifo_generator_0.xci](./fifo_generator_0.xci) | FIFO IP configuration |
| [morse2ascii_lut.mem](./morse2ascii_lut.mem) | ROM initialization data |
| [fifo_tb.v](./fifo_tb.v) | FIFO verification |
| [morse_top_tb.v](./morse_top_tb.v) | Integrated system verification |
| [synch_rom_tb.v](./synch_rom_tb.v) | ROM lookup verification |

### Supporting Modules

The extended application retained in Lab 10 provides
several supporting source files:

- morse_top.v
- morse_decoder.v
- shift_register.v
- sseg_display.v

Additional dependencies include button, udl_counter,
and synch_rom.

The original synch_rom module is not included in the
current retained file collection.

[View Lab 10 source files](../10-Morse-Decoder/)

---

## Build and Run

1. Create an RTL project in Vivado 2022.2.
2. Import the supporting Morse application modules.
3. Add morse2ascii_lut.mem as memory initialization data.
4. Include a compatible synch_rom implementation.
5. Import fifo_generator_0.xci.
6. Generate the FIFO IP output products.
7. Add the desired testbench as a simulation source.
8. Select the corresponding simulation top.
9. Run Behavioral Simulation and inspect the error counter.

For hardware implementation, select morse_top as the
top-level module and include compatible FPGA constraints.

The retained Lab 10 constraints require additional
assignments for read_btn and led_empty.

A complete standalone build requires the supporting
RTL modules and resolved hardware constraints.

---

## Engineering Skills Demonstrated

- Memory-based character decoding
- ROM initialization and address mapping
- ASCII data representation
- FIFO buffering and flow control
- Xilinx FPGA IP integration
- Synchronous data transfers
- Parameterized simulation
- Self-checking Verilog testbenches
- Hierarchical digital system integration

---

## Academic Context and Validation

| Category | Information |
|---|---|
| University | Cal Poly Pomona |
| Course | ECE 3300 |
| Laboratory | Lab 11 |
| Topic | Morse Code to ASCII |
| Academic Result | Full Credit |
| Development | Collaborative laboratory project |

The original source files, memory initialization data,
IP configuration, and testbenches are preserved.

The documentation identifies differences between retained
file revisions without modifying the academic implementation.

No new Vivado simulation, synthesis, or hardware testing
has been performed for this portfolio documentation.

## Acknowledgments

Developed collaboratively for ECE 3300 at Cal Poly Pomona.
Laboratory instructions and supporting instructional
resources were provided through the course.

## Navigation

[Previous Lab: Morse Decoder](../10-Morse-Decoder/README.md)

[Return to Main Repository](../README.md)
