# FPGA Morse Code Terminal

## Overview

This project implements an FPGA-based Morse code decoder using Verilog. The system converts push-button inputs into ASCII characters and transmits the decoded characters to a computer terminal using UART communication at 9600 baud.

The project integrates digital timing, finite state machines, shift registers, counters, ROM-based decoding, and serial communication.

## Project Objectives

- Detect dots, dashes, letter gaps, and word gaps from a push-button input.
- Store and decode Morse code sequences into ASCII characters.
- Implement UART serial communication.
- Display decoded characters on a computer terminal.
- Verify system functionality through Verilog testbenches.
- Implement the complete system on an FPGA.

## Tools and Technologies

- Verilog HDL
- AMD/Xilinx Vivado
- FPGA development board
- UART serial communication
- Xilinx FIFO Generator IP
- Serial terminal

## System Block Diagram

```mermaid
flowchart TD
    A[FPGA Push Button] --> B[Synchronizer and Debouncer]
    B --> C[Morse Decoder]
    C -->|Dot and Dash| D[5-bit Shift Register]
    C -->|Symbol Events| E[3-bit Symbol Counter]
    D --> F[Address Multiplexer]
    E --> F
    C -->|Word Gap| F
    F --> G[Morse-to-ASCII ROM]
    C -->|Letter and Word Gap| H[UART Write Control]
    H --> I[UART Transmitter and FIFO]
    G --> I
    I --> J[Serial TX]
    J --> K[Computer Terminal]
```

## System Design

### Morse Code Decoder

The Morse code decoder measures the duration of the push-button input to distinguish between dots and dashes. It also measures the time between inputs to identify letter gaps and word gaps.

The input signal passes through a synchronizer and debouncer to reduce the effects of mechanical button bouncing.

A dot is represented by a binary `0`, while a dash is represented by a binary `1`.

### Timing Parameters

The decoder uses a default timing unit of 10,000,000 clock cycles with a 100 MHz system clock.

| Event | Timing Threshold |
|---|---|
| Dot | Less than 0.3 seconds |
| Dash | Approximately 0.3 seconds or longer |
| Letter Gap | 1 second |
| Word Gap | 2 seconds |

### Shift Register and Counter

A five-bit shift register stores the received Morse code sequence, while a three-bit counter tracks the number of symbols entered.

The outputs of these modules are combined to generate an eight-bit address for the synchronous ROM.

### Morse-to-ASCII Conversion

The synchronous ROM uses the lookup table stored in `morse2ascii_lut.mem` to convert Morse code sequences into their corresponding ASCII characters.

A dedicated address is used to generate a space character when a word gap is detected.

The UART write control accounts for ROM latency and prevents additional writes when the transmit FIFO is full.

### UART Communication

The UART module transmits decoded ASCII characters from the FPGA to a computer terminal.

The UART timer final value is set to `650`, producing an approximate baud rate of 9600 bps using a 100 MHz system clock and a 16-tick timing scheme.

The UART receiver is not used in this application.

## UART State Diagram

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> Start: Data Available
    Start --> Data: Start Bit Complete
    Data --> Data: Transmit Next Bit
    Data --> Stop: Eight Bits Transmitted
    Stop --> Idle: Stop Bit Complete
```

The UART transmitter operates using four primary states:

- **Idle:** Waits for data to become available.
- **Start:** Transmits the start bit.
- **Data:** Transmits eight data bits, least significant bit first.
- **Stop:** Transmits the stop bit before returning to the idle state.

## Serial Terminal Configuration

| Parameter | Value |
|---|---|
| Baud Rate | 9600 |
| Data Bits | 8 |
| Parity | None |
| Stop Bits | 1 |
| Flow Control | None |

## Source Files

| File | Description |
|---|---|
| `morse_top.v` | Top-level system integration |
| `morse_decoder.v` | Detects Morse code symbols and gaps |
| `shift_register.v` | Stores Morse code symbols |
| `udl_counter.v` | Counts received symbols |
| `synch_rom.v` | Synchronous ASCII lookup ROM |
| `morse2ascii_lut.mem` | Morse-to-ASCII lookup table |
| `button.v` | Push-button conditioning |
| `synchronizer.v` | Synchronizes the input signal |
| `debouncer_delayed.v` | Removes mechanical button bouncing |
| `debouncer_delayed_fsm.v` | Debouncer finite state machine |
| `moore_edge_detector.v` | Detects signal transitions |
| `timer_parameter.v` | Parameterized timer |
| `timer_input.v` | UART timing generator |
| `uart.v` | UART integration module |
| `uart_tx.v` | UART transmitter |
| `uart_rx.v` | UART receiver |
| `fifo_generator_0.xci` | Xilinx FIFO Generator IP |
| `morse_top.xdc` | FPGA pin assignments and constraints |
| `uart_tb.v` | UART testbench |
| `morse_top_tb.v` | Integrated system testbench |

## Testbenches and Simulation

### UART Testbench

The UART testbench verifies the transmission of ASCII characters through the UART module.

The testbench transmits the message:

`HELLO`

It checks the start bit, eight data bits, and stop bit against their expected values.

#### UART Simulation Screenshot

<!-- Upload your UART simulation screenshot and update the path below. -->

<!-- ![UART Simulation](images/uart_tb.png) -->

### Morse Code Terminal Testbench

The integrated Morse code testbench verifies the conversion of Morse code inputs into ASCII characters and their subsequent transmission through UART.

A shortened timing unit is used to reduce the required simulation time.

| Morse Code Input | Expected Output |
|---|---|
| `.` | e |
| `--` | m |
| `.-` | a |
| `... --- ...` | sos |
| Word Gap | Space |

The expected decoded message is:

`e m a sos `

Both testbenches include character-level verification and report the number of detected errors.

The expected successful testbench result is:

```text
TEST COMPLETE: 0 errors
```

#### Morse Code Simulation Screenshot

<!-- Upload your Morse code simulation screenshot and update the path below. -->

<!-- ![Morse Code Simulation](images/morse_top_tb.png) -->

## FPGA Pin Assignments

| Signal | FPGA Pin | Description |
|---|---|---|
| clk | E3 | 100 MHz system clock |
| reset_n | C12 | Active-low reset |
| btn | N17 | Center push button |
| tx | D4 | UART transmission |

## FPGA Implementation

1. Create a new RTL project in Vivado.
2. Import all Verilog source files.
3. Import the Morse-to-ASCII memory file.
4. Import and configure the FIFO Generator IP.
5. Add the XDC constraints file.
6. Set `morse_top` as the top-level module.
7. Run behavioral simulations using the provided testbenches.
8. Run synthesis and implementation.
9. Generate the bitstream.
10. Program the FPGA.
11. Open a serial terminal configured for 9600 baud.
12. Enter Morse code using the FPGA push button.

## Hardware Demonstration

The hardware demonstration illustrates the conversion of Morse code inputs into readable ASCII characters displayed on a computer terminal.

<!-- Insert FPGA demonstration video link here. -->

<!-- [FPGA Demonstration Video](YOUR_VIDEO_URL) -->

## Concepts Demonstrated

- Digital logic design
- Sequential and combinational logic
- Finite state machines
- Shift registers and counters
- Signal synchronization
- Push-button debouncing
- ROM-based lookup tables
- FIFO buffering
- UART serial communication
- FPGA synthesis and implementation
- Verilog testbench development

## Conclusion

This project demonstrates the integration of multiple digital design components to implement an FPGA-based Morse code terminal. By combining timing detection, sequential logic, ROM-based ASCII conversion, and UART communication, the system is designed to translate Morse code inputs into readable text.

The project provides practical experience with Verilog, FPGA development, digital communication, and hardware verification.
