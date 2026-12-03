
# Lab 00 | Hierarchical Multiplexer Design

![FPGA](https://img.shields.io/badge/FPGA-Artix--7-blue)
![Board](https://img.shields.io/badge/Board-Nexys_A7--100T-green)
![Language](https://img.shields.io/badge/Language-Verilog_HDL-orange)
![IDE](https://img.shields.io/badge/IDE-Vivado_2022.2-red)
![Design](https://img.shields.io/badge/Design-Combinational_Logic-purple)
![Architecture](https://img.shields.io/badge/Architecture-Hierarchical-yellow)

## Overview

This project implements hierarchical multiplexer circuits using Verilog HDL and the Xilinx Artix-7 FPGA on the Digilent Nexys A7-100T development board.

The design progresses from a fundamental single-bit 2-to-1 multiplexer to a 3-bit 2-to-1 multiplexer and ultimately a hierarchical 3-bit 4-to-1 multiplexer.

Smaller Verilog modules are reused to construct increasingly complex digital circuits, demonstrating modular hardware design, combinational logic, Boolean algebra, signal routing, and FPGA hardware interfacing.

This laboratory introduces the complete FPGA development workflow, including RTL design, synthesis, implementation, bitstream generation, and physical hardware programming.

Developed as part of ECE 3300 at Cal Poly Pomona.

## Objectives

- Develop combinational digital circuits using Verilog HDL.
- Implement a single-bit 2-to-1 multiplexer.
- Apply Boolean algebra to digital circuit design.
- Construct multi-bit multiplexers through module instantiation.
- Implement hierarchical hardware architectures.
- Utilize internal signals and multi-bit buses.
- Configure FPGA input and output pins.
- Interface physical switches and LEDs.
- Understand the FPGA synthesis and implementation workflow.
- Develop reusable digital hardware components.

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
- USB programming interface

## Technical Specifications

| Parameter | Specification |
|---|---|
| FPGA family | Xilinx Artix-7 |
| Development board | Nexys A7-100T |
| FPGA device | xc7a100tcsg324-1 |
| Programming language | Verilog HDL |
| Development environment | Vivado 2022.2 |
| Logic type | Combinational |
| Design methodology | Hierarchical |
| Maximum input width | 3 bits per data input |
| Maximum number of data inputs | 4 |
| Output width | 3 bits |
| Select lines | 1 or 2 bits |
| Clock requirement | None |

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

The complete hierarchical 4-to-1 multiplexer contains three 3-bit 2-to-1 multiplexer instances, each of which contains three single-bit multiplexer instances.

This results in nine single-bit multiplexer instances before synthesis optimization.

## Module Organization

| Module | Function |
|---|---|
| mux_2x1_simple | Single-bit 2-to-1 multiplexer |
| mux_2x1_3bit | Three-bit 2-to-1 multiplexer |
| mux_4x1_3bit | Three-bit 4-to-1 multiplexer |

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

When the select signal is LOW, input x is selected.

When the select signal is HIGH, input y is selected.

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

### Verilog Implementation

The original implementation utilizes a continuous assignment statement and bitwise Boolean operators.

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

This represents a dataflow modeling approach to combinational logic design.

### Logical Architecture

```mermaid
flowchart LR
    X[X] --> A[AND Gate]
    S[S] --> N[NOT Gate]
    N --> A
    Y[Y] --> B[AND Gate]
    S --> B
    A --> C[OR Gate]
    B --> C
    C --> M[M]
```

The circuit combines one inverted select signal, two AND operations, and one OR operation.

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

## Part 1 FPGA Configuration

| Board Component | Verilog Signal | Function |
|---|---|---|
| SW0-SW2 | x[2:0] | First input bus |
| SW3-SW5 | y[2:0] | Second input bus |
| SW15 | s | Input selection |
| LED0-LED2 | m[2:0] | Selected output |
| LED15 | sLED | Select status |

### Expected Hardware Results

| X | Y | S | Expected Output |
|---|---|---|---|
| 101 | 011 | 0 | 101 |
| 101 | 011 | 1 | 011 |
| 000 | 111 | 0 | 000 |
| 000 | 111 | 1 | 111 |
| 110 | 001 | 0 | 110 |
| 110 | 001 | 1 | 001 |

The output LEDs are expected to display the selected three-bit input value.

The select-status LED mirrors the state of the select switch.

# Part 2 | Three-Bit 4-to-1 Multiplexer

## Overview

The second part extends the existing three-bit 2-to-1 multiplexer into a three-bit 4-to-1 multiplexer.

The design utilizes three instances of mux_2x1_3bit arranged in a two-stage selection architecture.

Two select signals determine which of the four three-bit input buses is routed to the output.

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
    M0 -->|f| M2["MUX M2"]
    M1 -->|g| M2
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

The intermediate results are stored on internal three-bit wires f and g.

### Second Stage

The final multiplexer instance, M2, selects between the intermediate results using select signal s1.

Its output becomes the final three-bit multiplexer result.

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

The hierarchy describes the RTL structure before synthesis. The final FPGA resource utilization depends on Vivado synthesis and optimization.

## Part 2 FPGA Configuration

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

The board assignments above follow the original laboratory manual.

## Expected Hardware Results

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

These examples represent calculated functional expectations based on the original Verilog implementation.

## Verilog Modeling Concepts

The laboratory introduces three common approaches to describing digital hardware.

| Modeling Style | Description |
|---|---|
| Structural | Connects individual gates or modules |
| Dataflow | Describes logic using continuous assignments |
| Behavioral | Describes circuit behavior using procedural blocks |

The available source files demonstrate dataflow modeling and hierarchical module instantiation.

Separate structural and behavioral single-bit implementations are described in the original laboratory manual but are not included in the available source archive.

## FPGA Development Workflow

```mermaid
flowchart TD
    A[Write Verilog RTL] --> B[Add Design Sources]
    B --> C[Select Top Module]
    C --> D[Configure XDC Constraints]
    D --> E[Run Synthesis]
    E --> F[Run Implementation]
    F --> G[Generate Bitstream]
    G --> H[Program FPGA]
    H --> I[Verify Switch and LED Operation]
```

### RTL Design

Describe the digital circuit using Verilog modules, signal declarations, Boolean expressions, and hierarchical module connections.

### Synthesis

Translate the Verilog hardware description into an optimized logical representation suitable for FPGA implementation.

### Implementation

Map the synthesized design onto the FPGA's available hardware resources and establish physical signal routing.

### Bitstream Generation

Generate the FPGA configuration file required to implement the designed circuit.

### Hardware Programming

Program the Nexys A7-100T using Vivado Hardware Manager.

### Hardware Verification

Use onboard switches to provide input combinations and observe the corresponding LED outputs.

## Design Characteristics

- Purely combinational logic.
- No clock signal required.
- No reset signal required.
- No sequential state storage.
- Reusable Verilog modules.
- Multi-bit parallel data processing.
- Hierarchical signal routing.
- Direct switch-to-LED hardware interaction.

## Source Code

| File | Description |
|---|---|
| [mux_2x1_simple.v](./mux_2x1_simple.v) | Single-bit dataflow multiplexer |
| [mux_2x1_3bit.v](./mux_2x1_3bit.v) | Hierarchical three-bit 2-to-1 multiplexer |
| [mux_4x1_3bit.v](./mux_4x1_3bit.v) | Two-stage three-bit 4-to-1 multiplexer |

All available original academic source files have been preserved without modifications.

## Build and Run

1. Open Xilinx Vivado.
2. Create a new RTL project.
3. Select the Artix-7 device xc7a100tcsg324-1.
4. Add the three Verilog source files.
5. Select mux_2x1_3bit as the top module for Part 1.
6. Alternatively, select mux_4x1_3bit as the top module for Part 2.
7. Obtain the Digilent Nexys A7-100T master XDC file.
8. Configure the constraints to match the selected top module and documented board assignments.
9. Run synthesis and implementation.
10. Generate the bitstream.
11. Connect the Nexys A7-100T development board.
12. Program the FPGA using Hardware Manager.
13. Verify the output using different switch combinations.

The original project-specific XDC file is not included in the available source archive.

When recreating the constraints, retain Digilent's original physical pin assignments and electrical standards.

## Functional Validation

The original laboratory assignment received full academic credit.

Static source code review confirms the intended Boolean logic, hierarchical module instantiation, internal bus connections, and multiplexer selection functionality.

The documented expected results are derived from the original source code and laboratory requirements.

No additional testbench, synthesis report, resource utilization report, or physical hardware measurements are included in the available source archive.

Synthesis and physical FPGA operation have not been independently reverified for this portfolio.

## Engineering Skills Demonstrated

- Verilog HDL programming
- RTL digital circuit design
- Combinational logic
- Boolean algebra
- Multiplexer architecture
- Dataflow modeling
- Hierarchical hardware design
- Module instantiation
- Named and positional port connections
- Multi-bit bus design
- Internal signal routing
- Parallel hardware operation
- Reusable hardware components
- FPGA pin configuration
- Switch and LED interfacing
- FPGA synthesis and implementation workflow
- Technical documentation

## Relationship to Future Projects

This laboratory establishes fundamental hardware design concepts used throughout subsequent FPGA projects.

Multiplexers provide essential selection and routing functionality in arithmetic circuits, calculators, memory systems, datapaths, and more complex digital architectures.

The hierarchical design approach introduced here serves as a foundation for developing reusable and scalable RTL modules.

## Acknowledgments

Developed as part of ECE 3300 laboratory coursework at California State Polytechnic University, Pomona.

Original laboratory instructions and instructional materials were provided by the course instructor.

Hardware platform provided by Digilent, utilizing Xilinx Artix-7 FPGA technology.

## Navigation

[Return to Artix-7 FPGA Digital Design Portfolio](../README.md)
