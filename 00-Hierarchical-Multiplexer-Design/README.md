
# Lab 00 | Hierarchical Multiplexer Design

![FPGA](https://img.shields.io/badge/FPGA-Artix--7-blue)
![Board](https://img.shields.io/badge/Board-Nexys_A7--100T-green)
![Language](https://img.shields.io/badge/Language-Verilog_HDL-orange)
![IDE](https://img.shields.io/badge/IDE-Vivado_2022.2-red)
![Design](https://img.shields.io/badge/Design-Combinational_Logic-purple)
![Architecture](https://img.shields.io/badge/Architecture-Hierarchical-yellow)

## Overview

This project implements hierarchical multiplexer circuits using Verilog HDL and the Xilinx Artix-7 FPGA on the Digilent Nexys A7-100T development board.

The design progresses from a fundamental single-bit 2-to-1 multiplexer to a three-bit 2-to-1 multiplexer and ultimately a hierarchical three-bit 4-to-1 multiplexer.

Smaller Verilog modules are reused to construct increasingly complex digital circuits, demonstrating modular hardware design, combinational logic, Boolean algebra, signal routing, and FPGA hardware interfacing.

The laboratory introduces the complete FPGA development workflow, including RTL design, synthesis, implementation, bitstream generation, and physical hardware programming.

The included source and constraint files represent the final integrated hardware demonstration and its supporting modules.

Developed as part of ECE 3300 at California State Polytechnic University, Pomona.

---

## Objectives

- Develop combinational digital circuits using Verilog HDL.
- Understand structural, dataflow, and behavioral modeling.
- Implement a single-bit 2-to-1 multiplexer.
- Apply Boolean algebra to digital circuit design.
- Construct multi-bit multiplexers through module instantiation.
- Implement hierarchical hardware architectures.
- Utilize internal signals and multi-bit buses.
- Configure FPGA input and output pins using XDC constraints.
- Interface physical switches and LEDs.
- Understand the FPGA synthesis and implementation workflow.
- Develop reusable digital hardware components.

---

## Technologies Used

### Software

- Xilinx Vivado 2022.2
- Verilog HDL
- RTL Design
- Xilinx Design Constraints (XDC)
- Vivado Synthesis
- Vivado Implementation
- Vivado Hardware Manager

### Hardware

- Digilent Nexys A7-100T development board
- Xilinx Artix-7 FPGA
- Onboard slide switches
- Onboard LEDs
- Micro-USB programming interface

---

## Technical Specifications

| Parameter | Specification |
|---|---|
| FPGA family | Xilinx Artix-7 |
| Development board | Nexys A7-100T |
| FPGA device | xc7a100tcsg324-1 |
| Hardware description language | Verilog HDL |
| Development environment | Vivado 2022.2 |
| Logic type | Combinational |
| Design methodology | Hierarchical |
| Data input width | 3 bits |
| Maximum number of data inputs | 4 |
| Output width | 3 bits |
| Select lines | 1 or 2 bits |
| Physical I/O connections | 19 in final design |
| Electrical standards | LVCMOS33 and LVCMOS18 |
| Clock requirement | None |
| Reset requirement | None |

---

## System Architecture

The system utilizes a hierarchical approach in which smaller multiplexer modules are instantiated to construct larger digital circuits.

```mermaid
flowchart TD
    A["mux_4x1_3bit"] -->|Instance M0| B["mux_2x1_3bit"]
    A -->|Instance M1| C["mux_2x1_3bit"]
    A -->|Instance M2| D["mux_2x1_3bit"]

    B --> E["3 single-bit MUX instances"]
    C --> F["3 single-bit MUX instances"]
    D --> G["3 single-bit MUX instances"]
```

The complete hierarchical 4-to-1 multiplexer contains three three-bit 2-to-1 multiplexer instances, each containing three single-bit multiplexer instances.

This results in nine single-bit multiplexer instances before synthesis optimization.

### Module Organization

| Module | Function |
|---|---|
| mux_2x1_simple | Single-bit 2-to-1 multiplexer |
| mux_2x1_3bit | Three-bit 2-to-1 multiplexer |
| mux_4x1_3bit | Three-bit 4-to-1 multiplexer |

---

# Part 1 | Single-Bit and Three-Bit Multiplexers

## Single-Bit 2-to-1 Multiplexer

A multiplexer is a combinational circuit that selects one of multiple input signals and routes it to a single output.

The single-bit 2-to-1 multiplexer contains two data inputs, one select input, and one output.

### Port Configuration

| Signal | Direction | Width | Description |
|---|---|---|---|
| x | Input | 1 bit | First data input |
| y | Input | 1 bit | Second data input |
| s | Input | 1 bit | Selection signal |
| m | Output | 1 bit | Selected data output |

### Boolean Expression

The multiplexer is described by the Boolean equation:

$$
m=\overline{s}x+sy
$$

- When the select signal is LOW, input x is selected.
- When the select signal is HIGH, input y is selected.

### Truth Table

| X | Y | S | M |
|---|---|---|---|
| 0 | 0 | 0 | 0 |
| 0 | 0 | 1 | 0 |
| 0 | 1 | 0 | 0 |
| 0 | 1 | 1 | 1 |
| 1 | 0 | 0 | 1 |
| 1 | 0 | 1 | 0 |
| 1 | 1 | 0 | 1 |
| 1 | 1 | 1 | 1 |

## Verilog Modeling Styles

The first laboratory exercise introduces three methods of describing equivalent combinational hardware.

### Structural Modeling

Structural modeling describes hardware through interconnected logic gates or lower-level modules.

A structural 2-to-1 multiplexer consists of:

- One NOT gate
- Two AND gates
- One OR gate

```mermaid
flowchart LR
    X[X] --> A[AND]
    S[Select] --> N[NOT]
    N --> A
    Y[Y] --> B[AND]
    S --> B
    A --> C[OR]
    B --> C
    C --> M[Output M]
```

### Dataflow Modeling

Dataflow modeling describes circuit functionality using continuous assignments and Boolean expressions.

The retained single-bit multiplexer implementation uses this modeling style.

```verilog
module mux_2x1_simple(
    input x,
    input y,
    input s,
    output m
    );

    assign m = (~s & x) | (s & y);

endmodule
```

This expression continuously evaluates the selected input and updates the output.

### Behavioral Modeling

Behavioral modeling describes the desired circuit behavior using procedural statements, such as an always block containing conditional logic.

For a multiplexer, the output is assigned input y when the select signal is HIGH and input x otherwise.

Assigning the output under both conditions ensures combinational behavior without requiring state storage.

### Modeling Style Comparison

| Modeling Style | Description | Primary Concept |
|---|---|---|
| Structural | Interconnected gates and modules | Hardware structure |
| Dataflow | Continuous assignments | Boolean expressions |
| Behavioral | Procedural conditional statements | Functional behavior |

All three approaches describe equivalent multiplexer functionality.

The final integrated implementation retains the dataflow module as its reusable single-bit building block.

---

## Three-Bit 2-to-1 Multiplexer

The single-bit multiplexer is extended to support three-bit input buses through hierarchical module instantiation.

Rather than rewriting the multiplexer logic for every bit, the design instantiates three copies of the original single-bit multiplexer.

### Port Configuration

| Signal | Direction | Width | Description |
|---|---|---|---|
| x | Input | 3 bits | First data bus |
| y | Input | 3 bits | Second data bus |
| s | Input | 1 bit | Selection signal |
| m | Output | 3 bits | Selected data bus |
| sLED | Output | 1 bit | Select status indicator |

### Selection Logic

| S | Output M |
|---|---|
| 0 | X |
| 1 | Y |

### Hierarchical Implementation

```verilog
assign sLED = s;

mux_2x1_simple M0(x[0], y[0], s, m[0]);
mux_2x1_simple M1(x[1], y[1], s, m[1]);
mux_2x1_simple M2(x[2], y[2], s, m[2]);
```

Each single-bit multiplexer controls one corresponding bit of the output bus.

All three instances share the same selection signal.

### Module Instance Configuration

| Instance | Inputs | Select | Output |
|---|---|---|---|
| M0 | x[0], y[0] | s | m[0] |
| M1 | x[1], y[1] | s | m[1] |
| M2 | x[2], y[2] | s | m[2] |

### Block Diagram

```mermaid
flowchart LR
    X0["X[0]"] --> M0["2:1 MUX"]
    Y0["Y[0]"] --> M0

    X1["X[1]"] --> M1["2:1 MUX"]
    Y1["Y[1]"] --> M1

    X2["X[2]"] --> M2["2:1 MUX"]
    Y2["Y[2]"] --> M2

    S[Select] --> M0
    S --> M1
    S --> M2
    S --> SL[sLED]

    M0 --> O0["M[0]"]
    M1 --> O1["M[1]"]
    M2 --> O2["M[2]"]
```

This approach demonstrates parallel hardware operation and reusable RTL design.

---

## Part 1 FPGA Configuration

| Board Component | Verilog Signal | Function |
|---|---|---|
| SW0-SW2 | x[2:0] | First input bus |
| SW3-SW5 | y[2:0] | Second input bus |
| SW15 | s | Input selection |
| LED0-LED2 | m[2:0] | Selected output |
| LED15 | sLED | Select status |

### Expected Hardware Results

| X | Y | S | Expected Output | LED15 |
|---|---|---|---|---|
| 101 | 011 | 0 | 101 | OFF |
| 101 | 011 | 1 | 011 | ON |
| 000 | 111 | 0 | 000 | OFF |
| 000 | 111 | 1 | 111 | ON |
| 110 | 001 | 0 | 110 | OFF |
| 110 | 001 | 1 | 001 | ON |

The output LEDs display the selected three-bit input value.

The select-status LED mirrors the state of the select switch.

---

# Part 2 | Three-Bit 4-to-1 Multiplexer

## Overview

The second part extends the existing three-bit 2-to-1 multiplexer into a three-bit 4-to-1 multiplexer.

The design utilizes three instances of mux_2x1_3bit arranged in a two-stage selection architecture.

Two select signals determine which of the four three-bit input buses is routed to the output.

This module represents the final integrated laboratory design.

## Port Configuration

| Signal | Direction | Width | Description |
|---|---|---|---|
| x | Input | 3 bits | Input bus 0 |
| y | Input | 3 bits | Input bus 1 |
| z | Input | 3 bits | Input bus 2 |
| w | Input | 3 bits | Input bus 3 |
| s0 | Input | 1 bit | First-stage select |
| s1 | Input | 1 bit | Second-stage select |
| m | Output | 3 bits | Selected output bus |
| s0LED | Output | 1 bit | First select status |
| s1LED | Output | 1 bit | Second select status |

## Selection Table

| S1 | S0 | Selected Input | Output |
|---|---|---|---|
| 0 | 0 | X | M = X |
| 0 | 1 | Y | M = Y |
| 1 | 0 | Z | M = Z |
| 1 | 1 | W | M = W |

## Two-Stage Multiplexer Architecture

```mermaid
flowchart LR
    X["X[2:0]"] --> M0["MUX M0"]
    Y["Y[2:0]"] --> M0

    Z["Z[2:0]"] --> M1["MUX M1"]
    W["W[2:0]"] --> M1

    S0[S0] --> M0
    S0 --> M1

    M0 -->|"f[2:0]"| M2["MUX M2"]
    M1 -->|"g[2:0]"| M2

    S1[S1] --> M2
    M2 --> M["M[2:0]"]

    S0 --> L0[s0LED]
    S1 --> L1[s1LED]
```

### First Stage

The first stage consists of two three-bit 2-to-1 multiplexers.

- M0 selects between X and Y.
- M1 selects between Z and W.
- Both instances utilize select signal s0.

The intermediate results are carried by internal three-bit wires f and g.

### Second Stage

The final multiplexer instance, M2, selects between the intermediate results using select signal s1.

Its output becomes the final three-bit multiplexer result.

---

## Verilog Implementation

### Internal Signals

```verilog
wire [2:0] f, g;
```

These internal buses connect the first selection stage to the final multiplexer.

### First-Stage Module Instantiation

```verilog
mux_2x1_3bit M0(
    .x(x),
    .y(y),
    .s(s0),
    .m(f),
    .sLED()
);

mux_2x1_3bit M1(
    .x(z),
    .y(w),
    .s(s0),
    .m(g),
    .sLED()
);
```

### Second-Stage Module Instantiation

```verilog
mux_2x1_3bit M2(
    .x(f),
    .y(g),
    .s(s1),
    .m(m),
    .sLED()
);
```

The design uses named port connections to clearly identify module inputs, outputs, and select signals.

The unused select-status outputs of the internal modules are intentionally left unconnected.

### Select Status Outputs

```verilog
assign s0LED = s0;
assign s1LED = s1;
```

These assignments allow the physical LEDs to indicate the current multiplexer selection.

## Hierarchical Module Reuse

| Design Level | Module | Instances |
|---|---|---|
| Level 1 | mux_4x1_3bit | 1 |
| Level 2 | mux_2x1_3bit | 3 |
| Level 3 | mux_2x1_simple | 9 |

The design illustrates how complex digital hardware can be developed through reusable smaller components.

The hierarchy describes the RTL structure before synthesis. Final FPGA resource utilization depends on Vivado synthesis and optimization.

---

# FPGA Hardware Implementation

## Part 2 Board Configuration

| Board Component | Verilog Signal | Function |
|---|---|---|
| SW0-SW2 | x[2:0] | Input bus X |
| SW3-SW5 | y[2:0] | Input bus Y |
| SW6-SW8 | z[2:0] | Input bus Z |
| SW9-SW11 | w[2:0] | Input bus W |
| SW14 | s0 | First-stage selection |
| SW15 | s1 | Second-stage selection |
| LED0-LED2 | m[2:0] | Selected output |
| LED14 | s0LED | First select status |
| LED15 | s1LED | Second select status |

## Hardware Data Flow

```mermaid
flowchart LR
    A["SW0-SW11"] --> B["Three-bit 4:1 MUX"]
    C["SW14-SW15"] --> B
    B --> D["LED0-LED2"]
    C --> E["LED14-LED15"]
```

The physical slide switches provide four three-bit binary input values.

The two select switches determine which input is routed to the output LEDs.

The select-status LEDs provide visual feedback indicating the active selection.

---

# FPGA Pin Constraints

The included XDC constraint file defines the physical FPGA pin assignments and electrical standards for the final Part 2 implementation.

The top-level module associated with these constraints is mux_4x1_3bit.

## Switch Pin Assignments

| Board Switch | Verilog Port | Package Pin | I/O Standard |
|---|---|---|---|
| SW0 | x[0] | J15 | LVCMOS33 |
| SW1 | x[1] | L16 | LVCMOS33 |
| SW2 | x[2] | M13 | LVCMOS33 |
| SW3 | y[0] | R15 | LVCMOS33 |
| SW4 | y[1] | R17 | LVCMOS33 |
| SW5 | y[2] | T18 | LVCMOS33 |
| SW6 | z[0] | U18 | LVCMOS33 |
| SW7 | z[1] | R13 | LVCMOS33 |
| SW8 | z[2] | T8 | LVCMOS18 |
| SW9 | w[0] | U8 | LVCMOS18 |
| SW10 | w[1] | R16 | LVCMOS33 |
| SW11 | w[2] | T13 | LVCMOS33 |
| SW14 | s0 | U11 | LVCMOS33 |
| SW15 | s1 | V10 | LVCMOS33 |

## LED Pin Assignments

| Board LED | Verilog Port | Package Pin | I/O Standard |
|---|---|---|---|
| LED0 | m[0] | H17 | LVCMOS33 |
| LED1 | m[1] | K15 | LVCMOS33 |
| LED2 | m[2] | J13 | LVCMOS33 |
| LED14 | s0LED | V12 | LVCMOS33 |
| LED15 | s1LED | V11 | LVCMOS33 |

## Electrical Configuration

The final design utilizes 19 physical FPGA I/O connections.

| Component | Quantity |
|---|---|
| Data input switches | 12 |
| Select switches | 2 |
| Data output LEDs | 3 |
| Select-status LEDs | 2 |
| Total | 19 |

The FPGA constraints utilize two electrical standards:

- LVCMOS33: 3.3 V CMOS signaling
- LVCMOS18: 1.8 V CMOS signaling

SW8 and SW9 utilize LVCMOS18 because they are connected to a 1.8 V FPGA I/O bank.

The remaining assigned pins utilize LVCMOS33.

The original constraint file preserves the board-specific physical pin assignments and electrical standards.

## Example XDC Configuration

### Data Input Switch

```tcl
set_property -dict { PACKAGE_PIN J15 IOSTANDARD LVCMOS33 } [get_ports { x[0] }];
```

### Select Switches

```tcl
set_property -dict { PACKAGE_PIN U11 IOSTANDARD LVCMOS33 } [get_ports { s0 }];
set_property -dict { PACKAGE_PIN V10 IOSTANDARD LVCMOS33 } [get_ports { s1 }];
```

### Data Output LEDs

```tcl
set_property -dict { PACKAGE_PIN H17 IOSTANDARD LVCMOS33 } [get_ports { m[0] }];
set_property -dict { PACKAGE_PIN K15 IOSTANDARD LVCMOS33 } [get_ports { m[1] }];
set_property -dict { PACKAGE_PIN J13 IOSTANDARD LVCMOS33 } [get_ports { m[2] }];
```

### Select Status LEDs

```tcl
set_property -dict { PACKAGE_PIN V12 IOSTANDARD LVCMOS33 } [get_ports { s0LED }];
set_property -dict { PACKAGE_PIN V11 IOSTANDARD LVCMOS33 } [get_ports { s1LED }];
```

No clock pin constraint is required because the design is purely combinational.

---

# Functional Verification

## Part 2 Expected Hardware Results

Assume the following three-bit input values:

| Input | Binary Value | Decimal Value |
|---|---|---|
| X | 101 | 5 |
| Y | 011 | 3 |
| Z | 110 | 6 |
| W | 001 | 1 |

The expected output for each select configuration is:

| SW15 | SW14 | Selected Input | LED2-LED0 | Decimal |
|---|---|---|---|---|
| 0 | 0 | X | 101 | 5 |
| 0 | 1 | Y | 011 | 3 |
| 1 | 0 | Z | 110 | 6 |
| 1 | 1 | W | 001 | 1 |

### Select Status Verification

| SW15 | SW14 | LED15 | LED14 |
|---|---|---|---|
| 0 | 0 | OFF | OFF |
| 0 | 1 | OFF | ON |
| 1 | 0 | ON | OFF |
| 1 | 1 | ON | ON |

### Example Hardware Demonstration

Configure the input switches as follows:

| Input | Switches in HIGH Position |
|---|---|
| X = 101 | SW0, SW2 |
| Y = 011 | SW3, SW4 |
| Z = 110 | SW7, SW8 |
| W = 001 | SW9 |

All remaining data switches are placed in the LOW position.

Changing SW14 and SW15 selects the desired input value without modifying the data switches.

| Operation | Select Configuration | Expected LEDs ON |
|---|---|---|
| Select X | SW14 LOW, SW15 LOW | LED0, LED2 |
| Select Y | SW14 HIGH, SW15 LOW | LED0, LED1, LED14 |
| Select Z | SW14 LOW, SW15 HIGH | LED1, LED2, LED15 |
| Select W | SW14 HIGH, SW15 HIGH | LED0, LED14, LED15 |

These examples represent expected functional behavior derived from the original Verilog implementation.

## Validation Status

The original laboratory assignment received full academic credit.

The available source files represent the final hierarchical multiplexer implementation and its supporting modules.

The original constraint configuration is included for the final hardware demonstration.

Static review covers:

- Single-bit multiplexer Boolean logic
- Three-bit parallel data selection
- Hierarchical module instantiation
- Internal bus connections
- Two-stage multiplexer selection
- Select-status LED functionality
- FPGA pin assignments
- Electrical I/O standards

Synthesis and physical FPGA operation have not been independently reverified for this portfolio.

---

# FPGA Development Workflow

```mermaid
flowchart TD
    A[Write Verilog RTL] --> B[Add Design Sources]
    B --> C[Select Top Module]
    C --> D[Add XDC Constraints]
    D --> E[Run Synthesis]
    E --> F[Run Implementation]
    F --> G[Generate Bitstream]
    G --> H[Program FPGA]
    H --> I[Verify Switch and LED Operation]
```

## RTL Design

Describe the digital circuit using Verilog modules, signal declarations, Boolean expressions, and hierarchical module connections.

## Synthesis

Translate the Verilog hardware description into an optimized logical representation suitable for FPGA implementation.

## Implementation

Map the synthesized design onto the FPGA's available hardware resources and establish physical signal routing.

## Bitstream Generation

Generate the FPGA configuration file required to implement the designed circuit.

## Hardware Programming

Program the Nexys A7-100T using Vivado Hardware Manager.

## Hardware Verification

Use onboard switches to provide input combinations and observe the corresponding LED outputs.

---

## Design Characteristics

- Purely combinational logic
- No clock signal required
- No reset signal required
- No sequential state storage
- Reusable Verilog modules
- Multi-bit parallel data processing
- Hierarchical signal routing
- Two-stage selection architecture
- Direct switch-to-LED hardware interaction
- Board-specific electrical configuration

---

# Repository Structure

```text
00-Hierarchical-Multiplexer-Design/
│
├── README.md
├── mux_2x1_simple.v
├── mux_2x1_3bit.v
├── mux_4x1_3bit.v
└── Nexys-A7-100T-Master.xdc
```

## Source Code and Constraints

| File | Description |
|---|---|
| [mux_2x1_simple.v](./mux_2x1_simple.v) | Single-bit dataflow multiplexer |
| [mux_2x1_3bit.v](./mux_2x1_3bit.v) | Hierarchical three-bit 2-to-1 multiplexer |
| [mux_4x1_3bit.v](./mux_4x1_3bit.v) | Final two-stage three-bit 4-to-1 multiplexer |
| [Nexys-A7-100T-Master.xdc](./Nexys-A7-100T-Master.xdc) | FPGA physical pin assignments and electrical standards |

The repository preserves the available original academic source and constraint files without modifications.

Earlier laboratory exercises are documented to provide context for the final integrated implementation.

---

# Build and Run

## Requirements

- Xilinx Vivado
- Digilent Nexys A7-100T development board
- Micro-USB programming cable
- Included Verilog source files
- Included XDC constraint file

## Part 2 Implementation

1. Open Xilinx Vivado.
2. Create a new RTL project.
3. Select the FPGA device xc7a100tcsg324-1.
4. Add all three Verilog source files.
5. Add Nexys-A7-100T-Master.xdc as a constraint file.
6. Set mux_4x1_3bit as the top-level module.
7. Run synthesis.
8. Run implementation.
9. Generate the bitstream.
10. Connect the Nexys A7-100T development board.
11. Open Hardware Manager.
12. Select Auto Connect.
13. Program the FPGA using the generated bitstream.
14. Set the four input values using SW0-SW11.
15. Select the desired input using SW14 and SW15.
16. Observe the selected output on LED0-LED2.
17. Verify the select-status indicators on LED14 and LED15.

## Part 1 Implementation

To reproduce the earlier three-bit 2-to-1 multiplexer independently:

1. Set mux_2x1_3bit as the top-level module.
2. Create a separate constraint configuration using the documented Part 1 board assignments.
3. Map SW15 to the select input s.
4. Map LED15 to the select-status output sLED.
5. Generate the bitstream.
6. Program the FPGA.
7. Verify that SW15 selects between input buses X and Y.

The included original XDC file is configured for Part 2 and should be preserved unchanged.

---

# Engineering Skills Demonstrated

## Digital Logic Design

- Boolean algebra
- Multiplexer architecture
- Combinational circuit design
- Truth table analysis
- Multi-bit signal selection
- Parallel data processing

## Verilog HDL

- Dataflow modeling
- Hierarchical RTL design
- Module instantiation
- Named port connections
- Positional port connections
- Internal wire declarations
- Multi-bit bus design
- Continuous assignments
- Reusable hardware components

## FPGA Development

- FPGA device selection
- XDC constraint configuration
- Physical package pin mapping
- Electrical I/O standards
- RTL synthesis
- FPGA implementation
- Bitstream generation
- Hardware programming
- Physical input and output interfacing

## Engineering Practices

- Modular system architecture
- Hardware abstraction
- Functional verification
- Technical documentation
- Source code organization
- Hardware and software integration

---

## Relationship to Future Projects

This laboratory establishes fundamental hardware design concepts used throughout subsequent FPGA projects.

Multiplexers provide essential selection and routing functionality in:

- Arithmetic logic units
- Digital calculators
- Memory systems
- Register selection
- Datapaths
- Processor architectures
- Digital control systems

The hierarchical design approach introduced here serves as a foundation for developing reusable and scalable RTL modules.

---

## Academic Context

| Category | Information |
|---|---|
| University | Cal Poly Pomona |
| Course | ECE 3300 |
| Laboratory | Lab 00 |
| Topic | Switches, LEDs, and Multiplexers |
| Platform | Artix-7 FPGA |
| Academic Result | Full Credit |

## Acknowledgments

Developed as part of ECE 3300 coursework at California State Polytechnic University, Pomona.

Original laboratory instructions and instructional materials were provided by the course instructor.

The hardware platform and board-level pin definitions are provided by Digilent, utilizing Xilinx Artix-7 FPGA technology.

---

## Navigation

[Return to Artix-7 FPGA Digital Design Portfolio](../README.md)
