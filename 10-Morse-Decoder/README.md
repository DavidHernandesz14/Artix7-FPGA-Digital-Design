
# Lab 10 | FPGA Morse Decoder

![FPGA](https://img.shields.io/badge/FPGA-Artix--7-blue)
![Board](https://img.shields.io/badge/Board-Nexys_A7--100T-green)
![Language](https://img.shields.io/badge/Language-Verilog_HDL-orange)
![IDE](https://img.shields.io/badge/IDE-Vivado_2022.2-red)
![Clock](https://img.shields.io/badge/Clock-100_MHz-yellow)
![Design](https://img.shields.io/badge/Design-Sequential_Logic-purple)

## Overview

This project implements a timing-based Morse code decoder using
Verilog HDL and the Digilent Nexys A7-100T FPGA development board.

The decoder distinguishes dots, dashes, letter gaps, and word gaps
by measuring the duration of a binary input signal.

Decoded symbols are stored in a five-bit shift register while a
three-bit counter tracks the number of received symbols.

The retained application also incorporates an extended Morse-to-ASCII
architecture with synchronous ROM lookup, FIFO buffering, and
hexadecimal display output.

Developed collaboratively as part of ECE 3300 at Cal Poly Pomona.

---

## Technical Specifications

| Parameter | Specification |
|---|---|
| FPGA | Xilinx Artix-7 |
| Device | xc7a100tcsg324-1 |
| Development environment | Vivado 2022.2 |
| System clock | 100 MHz |
| Clock period | 10 ns |
| Decoder timing register | 28 bits |
| Default UNIT parameter | 10,000,000 cycles |
| Symbol storage | 5 bits |
| Symbol counter | 3 bits |
| ROM address width | 8 bits |
| ROM data width | 8 bits |
| Display format | Two hexadecimal digits |
| Reset | Active-low asynchronous |

---

## Part 1 | Morse Decoder

The morse_decoder module measures the duration of the input
signal and generates four independent detection outputs.

| Signal | Direction | Function |
|---|---|---|
| clk | Input | System clock |
| reset_n | Input | Active-low reset |
| b | Input | Binary Morse signal |
| dot | Output | Short pulse detected |
| dash | Output | Long pulse detected |
| lg | Output | Letter gap detected |
| wg | Output | Word gap detected |

### Decoder Architecture

```mermaid
flowchart LR
    B["Input b"] --> EDGE["Edge Detection"]
    CLK["System Clock"] --> TIMER["28-bit Timer"]
    EDGE --> TIMER
    TIMER --> LOGIC["Duration Comparison"]
    EDGE --> LOGIC
    LOGIC --> DOT["dot"]
    LOGIC --> DASH["dash"]
    LOGIC --> LG["lg"]
    LOGIC --> WG["wg"]
```

The decoder compares the current input against its previous
value to identify rising and falling transitions.

A rising input transition begins a new symbol.
A falling transition evaluates the measured pulse duration.

The timer is cleared whenever the input changes and saturates
at 20 times UNIT.

### Morse Timing

The original laboratory specifies a nominal time unit of 50 ms.

| Morse Element | Standard Units | Laboratory Duration |
|---|---|---|
| Dot | 1 | 50 ms |
| Dash | 3 | 150 ms |
| Symbol gap | 1 | 50 ms |
| Letter gap | 3 | 150 ms |
| Word gap | 7 | 350 ms |

The retained decoder uses different configurable thresholds:

| Detection | RTL Condition | Nominal Hardware Timing |
|---|---|---|
| Dot | timer < 3 × UNIT | Below 300 ms |
| Dash | timer >= 3 × UNIT | At least 300 ms |
| Letter gap | timer == 10 × UNIT - 1 | Approximately 1 second |
| Word gap | timer == 20 × UNIT - 1 | Approximately 2 seconds |

These values are calculated using the retained default UNIT
parameter and a 100 MHz system clock.

The retained timing configuration therefore differs from the
original 50 ms laboratory specification.

### Detection Logic

```verilog
if (b)
    started <= 1;
else if (timer < 3 * UNIT)
    dot <= 1;
else
    dash <= 1;
```

All four detection outputs default to zero on each clock cycle.
A matching condition asserts the corresponding output for one
clock cycle.

Gap detection is enabled only after Morse input activity begins,
preventing idle startup conditions from producing gap events.

---

## Part 2 | Morse Decoder Application

The original laboratory requires integrating the decoder with
a five-bit shift register and a three-bit up/down/load counter.

### Required Architecture

```mermaid
flowchart LR
    BTN["Pushbutton"] --> DEC["Morse Decoder"]
    DEC -->|"dot"| OR["OR Gate"]
    DEC -->|"dash"| OR
    DEC -->|"dash / SI"| SR["5-bit Shift Register"]
    OR -->|"shift"| SR
    OR -->|"enable"| COUNT["3-bit Counter"]
    COUNT -->|"Q = 5"| LOAD["Load Zero"]
    LOAD --> COUNT
    SR --> DISP["Seven-Segment Display"]
    COUNT --> DISP
```

The original assignment specifies displaying the five stored
symbols on AN0-AN4 and the symbol count on AN7.

The retained top-level application instead routes these values
into a Morse-to-ASCII lookup system.

### Symbol Storage

The shift register represents Morse symbols as binary values:

- Dot = 0
- Dash = 1

```verilog
assign shift = dot | dash;
assign clear = lg | wg;
```

When a symbol is detected, the register shifts left and inserts
the dash signal into its least significant bit.

```verilog
Q <= {Q[3:0], SI};
```

The register clears on reset or a detected letter or word gap.

| Character | Morse Code | Stored Bits | Count |
|---|---|---|---|
| E | . | 00000 | 1 |
| T | - | 00001 | 1 |
| A | .- | 00001 | 2 |
| N | -. | 00010 | 2 |
| S | ... | 00000 | 3 |
| O | --- | 00111 | 3 |
| H | .... | 00000 | 4 |
| 0 | ----- | 11111 | 5 |

The separate symbol count distinguishes patterns that would
otherwise produce identical five-bit register values.

### Symbol Counter

The retained application configures a three-bit udl_counter
with incrementing and parallel-load functionality.

```verilog
.enable(shift | clear),
.up(1'b1),
.load(clear | (count == 3'd5)),
.D(3'b000)
```

The counter increments when a symbol is received.

The load input is asserted when the count reaches five or a
gap is detected. Because loading is controlled by enable,
reaching five does not independently reset the counter until
another shift or clear event occurs.

---

## Retained Extended Application

The retained morse_top module includes additional functionality
beyond the original Lab 10 display requirements.

```mermaid
flowchart TD
    BTN["Morse Pushbutton"] --> BC["Button Conditioning"]
    BC --> DEC["Morse Decoder"]
    DEC --> SR["5-bit Shift Register"]
    DEC --> CNT["3-bit Symbol Counter"]
    SR --> ADDR["8-bit ROM Address"]
    CNT --> ADDR
    DEC -->|"Word Gap"| ADDR
    ADDR --> ROM["Synchronous Morse-to-ASCII ROM"]
    ROM --> FIFO["FIFO Buffer"]
    DEC --> CTRL["FIFO Write Control"]
    CTRL --> FIFO
    READ["Read Pushbutton"] --> FIFO
    FIFO --> DISP["Hexadecimal Display Driver"]
    FIFO --> LED["Empty Indicator"]
```

### Morse-to-ASCII Lookup

The ROM address combines the three-bit symbol count with
the five-bit Morse pattern.

```verilog
assign rom_addr = wg ? 8'hE0 :
                  {count, morse_bits};
```

A word gap selects the dedicated address 0xE0.

Letter and word gap signals are delayed by one clock cycle
to accommodate the synchronous ROM interface.

The actual ROM contents are not included in the retained files.

### FIFO Buffering

The FIFO stores decoded character data for subsequent reading.

```verilog
assign we = reset_n & ~full &
            (lg_delayed | wg_delayed);

assign re = reset_n & ~empty & read_pulse;
```

The control logic prevents writes when the FIFO is full and
prevents reads when it is empty.

A separate pushbutton produces the FIFO read event.

---

## Seven-Segment Display

The retained sseg_display module displays an eight-bit value
as two hexadecimal digits on AN1 and AN0.

For example, an ASCII value of 0x41 would display:

```text
 AN7 AN6 AN5 AN4 AN3 AN2 AN1 AN0
  -   -   -   -   -   -   4   1
```

The hexadecimal display does not render the literal ASCII
character. It displays its numerical hexadecimal encoding.

A 17-bit refresh counter controls digit multiplexing through
timer[16].

| Parameter | Value |
|---|---|
| Digit selection interval | 655.36 microseconds |
| Complete display frame | 1.31072 milliseconds |
| Display frame frequency | Approximately 762.94 Hz |
| Active digits | AN0 and AN1 |
| Decimal point | Disabled |

---

## FPGA Hardware Configuration

| Interface | FPGA Pin | Function |
|---|---|---|
| clk | E3 | 100 MHz system clock |
| btn | N17 | Center Morse input button |
| reset_n | C12 | CPU reset button |
| dp | H15 | Decimal point |

### Display Constraints

| Segment Port | FPGA Pin |
|---|---|
| seg[6] | T10 |
| seg[5] | R10 |
| seg[4] | K16 |
| seg[3] | K13 |
| seg[2] | P15 |
| seg[1] | T11 |
| seg[0] | L18 |

All eight anode outputs are assigned in morse_constraints.xdc.

The constraint file uses LVCMOS33 signaling and defines a
10 ns system clock period.

The retained XDC contains 19 physical pin assignments.

The extended read_btn and led_empty ports are not assigned
physical pins in this constraint file.

---

## Behavioral Simulation

The tb_morse_decoder module independently tests the decoder.

The testbench reduces UNIT to 10 for accelerated simulation.

```verilog
morse_decoder #(.UNIT(10)) uut (...);

always #5 clk = ~clk;
```

### Testbench Coverage

| Test | Input Duration | Expected Result |
|---|---|---|
| Reset | 20 ns | Clear decoder state |
| Short pulse | 150 ns | dot asserted |
| Intermediate gap | 100 ns | No letter or word gap |
| Long pulse | 350 ns | dash asserted |
| Final idle interval | 800 ns | No letter or word gap |

### Simulation Timing Analysis

With UNIT = 10 and a 10 ns clock period:

- Dot/dash threshold: approximately 300 ns
- Letter gap threshold: approximately 1,000 ns
- Word gap threshold: approximately 2,000 ns

Although the testbench includes an idle interval intended to
test gap detection, the final 800 ns delay is shorter than
both configured gap thresholds.

The retained testbench therefore provides sufficient stimulus
for dot and dash detection, but not complete gap detection.

These results are derived from static RTL and testbench review,
not newly executed simulation measurements.

---

## Repository Structure

```text
10-Morse-Decoder/
|-- README.md
|-- morse_decoder.v
|-- morse_top.v
|-- shift_register.v
|-- sseg_display.v
|-- tb_morse_decoder.v
`-- morse_constraints.xdc
```

| File | Description |
|---|---|
| [morse_decoder.v](./morse_decoder.v) | Timing and symbol detection |
| [morse_top.v](./morse_top.v) | Extended integrated application |
| [shift_register.v](./shift_register.v) | Five-bit symbol storage |
| [sseg_display.v](./sseg_display.v) | Hexadecimal display driver |
| [tb_morse_decoder.v](./tb_morse_decoder.v) | Decoder simulation stimulus |
| [morse_constraints.xdc](./morse_constraints.xdc) | FPGA pin assignments |

### External Dependencies

The retained extended top-level references the following
supporting modules that are not included in this folder:

| Module | Purpose |
|---|---|
| button | Pushbutton conditioning |
| udl_counter | Symbol counting |
| synch_rom | Morse-to-ASCII lookup |
| fifo_generator_0 | Character buffering |

The standalone morse_decoder module does not require these
external dependencies.

---

## Build and Run

### Part 1: Behavioral Simulation

1. Create an RTL project in Vivado 2022.2.
2. Add morse_decoder.v as a design source.
3. Add tb_morse_decoder.v as a simulation source.
4. Set tb_morse_decoder as the simulation top.
5. Run Behavioral Simulation.
6. Inspect b, timer, dot, dash, lg, and wg.

### Part 2: FPGA Implementation

1. Select the xc7a100tcsg324-1 FPGA device.
2. Import the retained design files.
3. Include the required supporting modules and FIFO IP.
4. Add morse_constraints.xdc.
5. Set morse_top as the top-level module.
6. Resolve the additional hardware port constraints.
7. Run synthesis, implementation, and bitstream generation.
8. Program the FPGA through Hardware Manager.

The retained extended application requires its external
dependencies and additional pin assignments for a complete
standalone hardware build.

---

## Implementation Notes

- The original laboratory requires 50 ms timing units.
  The retained decoder uses a different default timing parameter.
- The original Part 2 requires displaying raw Morse symbols
  and their count on six display digits.
- The retained top-level instead implements a ROM/FIFO-based
  architecture with a two-digit hexadecimal display.
- The retained testbench does not wait long enough to trigger
  the letter and word gap outputs.
- All original source files are preserved without modification.

---

## Engineering Skills Demonstrated

- Timing-based signal decoding
- Digital edge detection
- Parameterized Verilog design
- Sequential counters and shift registers
- Morse symbol encoding
- Synchronous ROM interfacing
- FIFO control logic
- Hexadecimal seven-segment display multiplexing
- Behavioral simulation
- FPGA hardware integration

---

## Academic Context and Validation

| Category | Information |
|---|---|
| University | Cal Poly Pomona |
| Course | ECE 3300 |
| Laboratory | Lab 10 |
| Topic | Morse Decoder |
| Academic Result | Full Credit |
| Development | Collaborative laboratory project |

The original academic implementation is preserved.

Documentation distinguishes the original laboratory requirements
from the retained extended application.

No new simulation, synthesis, or physical FPGA verification
has been performed for this portfolio documentation.

## Acknowledgments

Developed collaboratively for ECE 3300 at Cal Poly Pomona.
Laboratory instructions and supporting instructional modules
were provided through the course.

## Navigation

[Previous Lab: Vending Machine Controller](../09-Vending-Machine-Controller/README.md)

[Return to Main Repository](../README.md)
