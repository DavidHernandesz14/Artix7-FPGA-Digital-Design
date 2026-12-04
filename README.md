
# Artix-7 FPGA Digital Design Portfolio

![FPGA](https://img.shields.io/badge/FPGA-Xilinx_Artix--7-blue)
![Board](https://img.shields.io/badge/Board-Nexys_A7--100T-green)
![Language](https://img.shields.io/badge/Language-Verilog_HDL-orange)
![IDE](https://img.shields.io/badge/IDE-Vivado_2022.2-red)
![Clock](https://img.shields.io/badge/Clock-100_MHz-yellow)
![Design](https://img.shields.io/badge/Design-RTL-purple)
![Communication](https://img.shields.io/badge/Communication-UART-blueviolet)
![University](https://img.shields.io/badge/University-Cal_Poly_Pomona-darkgreen)

## Overview

This repository showcases a comprehensive collection of FPGA-based
digital design projects developed using Verilog HDL, Xilinx Vivado,
and the Digilent Nexys A7-100T development board.

The portfolio demonstrates a progressive approach to digital hardware
engineering, beginning with fundamental combinational circuits and
advancing toward sequential systems, finite state machines,
memory-based architectures, and serial communication.

The culminating project implements a Morse code communication system
that converts manually entered Morse symbols into ASCII characters
and transmits the decoded messages to a computer through UART,
using PuTTY as the serial terminal.

These projects were developed collaboratively as part of ECE 3300
coursework at California State Polytechnic University, Pomona.

---

## Development Platform

| Component | Specification |
|---|---|
| Development Board | Digilent Nexys A7-100T |
| FPGA Family | Xilinx Artix-7 |
| FPGA Device | xc7a100tcsg324-1 |
| Hardware Description Language | Verilog HDL |
| Development Environment | Xilinx Vivado 2022.2 |
| System Clock | 100 MHz |
| Simulation | Vivado Behavioral Simulation |
| Hardware Constraints | Xilinx Design Constraints (XDC) |
| Memory IP | Xilinx FIFO Generator |
| Serial Communication | UART |
| Serial Terminal | PuTTY |
| Version Control | Git and GitHub |

---

## Laboratory Portfolio

The laboratory projects are organized in sequential order,
with each project building upon previously developed digital
design concepts.

| Lab | Project | Key Engineering Concepts |
|---|---|---|
| 00 | [Hierarchical Multiplexer Design](./00-Hierarchical-Multiplexer-Design/) | Combinational logic, multiplexers, hierarchical design |
| 01 | [Carry-Save Multiplier and Calculator](./01-Carry-Save-Multiplier-and-Calculator/) | Binary arithmetic, full adders, multiplication |
| 02 | [Binary-to-BCD Converter](./02-Binary-to-BCD-Converter/) | Double dabble algorithm, numerical conversion |
| 03 | [Combinational Circuit Building Blocks](./03-Combinational-Circuit-Building-Blocks/) | Priority encoders, decoders, seven-segment displays |
| 04 | [Register File and Accumulator](./04-Register-File-and-Accumulator/) | Registers, memory, tri-state buses, arithmetic feedback |
| 05 | Time-Multiplexed Seven-Segment Driver | Display multiplexing, timers, up/down/load counters |
| 06 | [Digital Stopwatch](./06-Digital-Stopwatch/) | Timing circuits, BCD counters, sequential control |
| 07 | [Finite State Machines](./07-Finite-State-Machines/) | Mealy and Moore FSMs, sequence detection |
| 08 | [Parking Lot Occupancy Counter](./08-Parking-Lot-Occupancy-Counter/) | Sensor sequence detection, bounded up/down counting |
| 09 | [Vending Machine Controller](./09-Vending-Machine-Controller/) | Transaction control, monetary arithmetic, change calculation |
| 10 | [Morse Decoder](./10-Morse-Decoder/) | Pulse-duration detection, shift registers, symbol counting |
| 11 | [Morse Code to ASCII](./11-Morse-Code-to-ASCII/) | ROM lookup tables, ASCII conversion, FIFO buffering |
| 12 | Morse Code to ASCII with UART | Serial communication, UART transmission, PuTTY integration |

Lab 05 source files are pending archival from the collaborative
laboratory work. Lab 12 represents the final integrated project;
its individual source archive has not yet been added.

---

## Engineering Development Progression

```mermaid
flowchart TD
    A["Labs 00-03: Combinational Logic"]
    B["Labs 04-06: Sequential Logic and Timing"]
    C["Lab 07: Finite State Machines"]
    D["Labs 08-09: Integrated Digital Controllers"]
    E["Lab 10: Morse Signal Decoding"]
    F["Lab 11: ROM and FIFO Integration"]
    G["Lab 12: UART Serial Communication"]

    A --> B --> C --> D --> E --> F --> G
```

### Combinational Logic

- Hierarchical multiplexers
- Full adders and arithmetic circuits
- Carry-save multiplication
- Binary-to-BCD conversion
- Priority encoders and decoders
- Seven-segment display encoding

### Sequential Logic

- Register files and accumulators
- Clock-driven counters
- Up/down/load counters
- Shift registers
- Timer-based control
- Time-multiplexed displays

### Digital Control Systems

- Mealy and Moore finite state machines
- Overlapping sequence detection
- Bidirectional vehicle detection
- Occupancy counter control
- Vending machine transaction processing

### Memory and Communication

- Synchronous ROM lookup tables
- ASCII character encoding
- FIFO data buffering
- FPGA IP integration
- UART serial transmission
- Computer-to-FPGA interfacing

---

## Featured Projects

### Digital Stopwatch | Lab 06

An FPGA-based stopwatch that integrates timing circuits,
BCD counters, pushbutton controls, and multiplexed
seven-segment displays.

Features include:

- Minutes, seconds, and hundredths-of-a-second representation
- Start, pause, and resume functionality
- Counter rollover and carry propagation
- Clock-driven display multiplexing

[View Project](./06-Digital-Stopwatch/)

---

### Parking Lot Occupancy Counter | Lab 08

An integrated digital control system that identifies vehicle
entry and exit through sequential activation of two simulated
sensors.

Features include:

- FSM-based directional movement detection
- Independent entry and exit signals
- Up/down occupancy counting
- Counter boundary protection
- Seven-segment occupancy display

[View Project](./08-Parking-Lot-Occupancy-Counter/)

---

### Vending Machine Controller | Lab 09

An FPGA-based vending machine that accepts simulated nickel,
dime, and quarter inputs for a product costing 25 cents.

Features include:

- FSM-based transaction control
- Monetary accumulation
- Automatic change calculation
- LED-based coin return indicators
- Multiplexed total and change display

[View Project](./09-Vending-Machine-Controller/)

---

### Morse Code to ASCII Communication System | Labs 10-12

The culminating project integrates timing-based signal decoding,
memory lookup, FIFO buffering, and UART communication into a
complete digital communication application.

The user enters Morse symbols through an FPGA pushbutton.
The system measures input duration, distinguishes dots and dashes,
and stores the resulting binary pattern.

A ROM lookup table converts each completed Morse pattern into
its corresponding ASCII character. The decoded characters are
buffered using FIFO memory before serial transmission.

UART communication allows the decoded messages to be received
and displayed on a computer using PuTTY.

#### System Architecture

```mermaid
flowchart TD
    A["Morse Input Pushbutton"]
    B["Morse Decoder"]
    C["5-bit Shift Register"]
    D["3-bit Symbol Counter"]
    E["Morse-to-ASCII ROM"]
    F["FIFO Buffer"]
    G["UART Transmitter"]
    H["USB Serial Interface"]
    I["Computer / PuTTY Terminal"]
    J["Seven-Segment Display"]

    A --> B
    B --> C
    B --> D
    C --> E
    D --> E
    E --> F
    F --> G
    G --> H
    H --> I
    F --> J
```

#### Communication Example

    Morse Input:  ... --- ...
    ASCII Text:   SOS

The final project demonstrates the conversion of a manually
generated binary timing signal into human-readable text through
a complete FPGA-based processing and communication pipeline.

#### Key Technologies

- Timing-based Morse decoding
- Digital edge detection
- Five-bit symbol storage
- Three-bit symbol counting
- Memory-based ASCII conversion
- Synchronous ROM interfacing
- FIFO buffering
- UART serial communication
- PuTTY terminal interfacing

#### Project Development

- [Lab 10: Morse Decoder](./10-Morse-Decoder/)
- [Lab 11: Morse Code to ASCII](./11-Morse-Code-to-ASCII/)
- Lab 12: Morse Code to ASCII with UART Communication

---

## Hardware Description and RTL Design

The projects utilize Verilog HDL to implement reusable,
hierarchical digital hardware components.

Design techniques include:

- Structural, behavioral, and dataflow modeling
- Parameterized module development
- Combinational and sequential always blocks
- Blocking and nonblocking assignments
- Synchronous and asynchronous reset architectures
- Module instantiation and hierarchical integration
- Clock-enable and timing control
- State transition logic
- Memory initialization and interfacing

Reusable modules developed throughout the laboratories
provide building blocks for increasingly complex digital systems.

---

## Simulation and Verification

Functional verification was incorporated throughout the
laboratory development process using Verilog testbenches
and Vivado Behavioral Simulation.

Verification methods include:

- Controlled input stimulus
- Simulation clock generation
- Self-checking testbenches
- Expected output comparisons
- Error counters
- Waveform inspection
- State transition verification
- Arithmetic boundary testing
- FIFO read/write verification
- ROM lookup validation
- Physical FPGA demonstrations
- UART serial terminal testing

The original laboratory implementations received full academic
credit.

The repository preserves the available academic source files.
Individual laboratory documentation identifies retained file
revisions, external dependencies, and build limitations where
applicable.

No claim is made that every archived folder is independently
buildable or that every retained testbench has been rerun
for this portfolio.

---

## FPGA Development Workflow

```mermaid
flowchart LR
    A["Design Requirements"]
    B["RTL Architecture"]
    C["Verilog Implementation"]
    D["Behavioral Simulation"]
    E["Synthesis"]
    F["Implementation"]
    G["Bitstream Generation"]
    H["FPGA Programming"]
    I["Hardware Verification"]

    A --> B --> C --> D --> E --> F --> G --> H --> I
```

The projects follow a conventional FPGA development workflow,
from RTL design and functional simulation through synthesis,
implementation, and physical hardware verification where
required by the laboratory.

---

## Repository Organization

    Artix7-FPGA-Digital-Design/
    |
    |-- README.md
    |
    |-- 00-Hierarchical-Multiplexer-Design/
    |-- 01-Carry-Save-Multiplier-and-Calculator/
    |-- 02-Binary-to-BCD-Converter/
    |-- 03-Combinational-Circuit-Building-Blocks/
    |-- 04-Register-File-and-Accumulator/
    |-- 06-Digital-Stopwatch/
    |-- 07-Finite-State-Machines/
    |-- 08-Parking-Lot-Occupancy-Counter/
    |-- 09-Vending-Machine-Controller/
    |-- 10-Morse-Decoder/
    `-- 11-Morse-Code-to-ASCII/

Lab 05 and Lab 12 are included in the portfolio overview
but are not yet represented in the archived folder structure.

Each archived laboratory contains available original files,
including:

| Extension | Purpose |
|---|---|
| .v | Verilog RTL and simulation testbenches |
| .xdc | FPGA pin assignments and timing constraints |
| .mem | Memory initialization data |
| .xci | Xilinx IP configuration |
| .md | Technical project documentation |

Generated synthesis and implementation files are excluded
to maintain a source-focused engineering portfolio.

---

## Getting Started

### Requirements

- Xilinx Vivado 2022.2
- Verilog HDL source files
- Digilent Nexys A7-100T development board
- USB programming cable
- PuTTY for UART communication projects

### Simulation

1. Clone or download the repository.
2. Open the desired laboratory folder.
3. Review its individual README.
4. Create a Vivado RTL project.
5. Import the required design and simulation sources.
6. Include any required supporting modules or IP.
7. Set the appropriate simulation top.
8. Run Behavioral Simulation.

### Hardware Implementation

1. Select the xc7a100tcsg324-1 FPGA device.
2. Import the required RTL source files.
3. Add compatible XDC constraints.
4. Resolve supporting module and IP dependencies.
5. Select the appropriate top-level module.
6. Run synthesis and implementation.
7. Generate the bitstream.
8. Program the FPGA through Vivado Hardware Manager.
9. Perform the documented hardware tests.

### UART Communication

For the final Morse communication project:

1. Program the FPGA with the UART-enabled design.
2. Connect the development board to the computer.
3. Identify the assigned serial COM port.
4. Open PuTTY and select Serial communication.
5. Configure the serial settings to match the UART design.
6. Enter Morse symbols using the FPGA input controls.
7. Observe the decoded ASCII text in the terminal.

Exact UART settings depend on the final implementation.

---

## Technical Skills

| Category | Skills |
|---|---|
| Hardware Description | Verilog HDL, RTL modeling |
| FPGA Development | Xilinx Artix-7, Vivado, hardware programming |
| Digital Logic | Multiplexers, encoders, decoders, arithmetic circuits |
| Sequential Logic | Registers, counters, shift registers, timers |
| Control Systems | Mealy FSMs, Moore FSMs, sequential controllers |
| Memory Architecture | Register files, ROM, lookup tables, FIFO |
| Communication | UART, ASCII encoding, serial terminals |
| Hardware Interfacing | Pushbuttons, switches, LEDs, seven-segment displays |
| Verification | Testbenches, waveform analysis, functional testing |
| Development Tools | GitHub, Vivado, PuTTY |

---

## Learning Outcomes

Through this laboratory series, the project team developed
practical experience in:

- Translating engineering requirements into RTL architectures.
- Designing reusable combinational and sequential circuits.
- Integrating multiple hardware modules into complete systems.
- Developing and analyzing finite state machines.
- Implementing memory-based digital processing.
- Verifying functionality through behavioral simulation.
- Configuring physical FPGA interfaces.
- Establishing serial communication between an FPGA and a computer.
- Documenting engineering designs using technical diagrams and
  organized source repositories.

---

## Academic Context

| Category | Information |
|---|---|
| University | California State Polytechnic University, Pomona |
| Course | ECE 3300 |
| Subject | Digital Design |
| Platform | Xilinx Artix-7 FPGA |
| Laboratory Series | Labs 00-12 |
| Total Laboratories | 13 |
| Development | Collaborative academic projects |
| Academic Result | Full Credit |

---

## Contributors

**David Hernandez**

- Verilog RTL development
- Digital circuit design
- FPGA implementation
- Behavioral simulation
- Hardware verification
- Technical portfolio documentation

**Laboratory Partner**

- Collaborative digital system development
- Laboratory implementation and verification

This repository represents collaborative laboratory work.
Individual contributions may vary across projects.

---

## Acknowledgments

Developed as part of ECE 3300 coursework at Cal Poly Pomona.

Credit is given to the course instructor for laboratory
requirements, instructional resources, and provided starter code.

The Nexys A7-100T development platform is provided by Digilent
and utilizes Xilinx Artix-7 FPGA technology.

Original academic implementations and supporting instructional
materials are acknowledged throughout the individual laboratory
documentation.

---

## Repository Purpose

This repository serves as a technical engineering portfolio
demonstrating practical experience in FPGA development,
digital logic design, hardware description languages,
embedded hardware interfaces, and digital communication systems.

It documents the progression from fundamental digital circuits
to a complete FPGA-based Morse-to-ASCII UART communication system.

