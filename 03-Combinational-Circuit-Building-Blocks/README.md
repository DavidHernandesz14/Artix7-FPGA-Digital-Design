
# Lab 03 | Combinational-Circuit Building Blocks

![FPGA](https://img.shields.io/badge/FPGA-Artix--7-blue)
![Board](https://img.shields.io/badge/Board-Nexys_A7--100T-green)
![Language](https://img.shields.io/badge/Language-Verilog_HDL-orange)
![IDE](https://img.shields.io/badge/IDE-Vivado_2022.2-red)
![Design](https://img.shields.io/badge/Design-Combinational_Logic-purple)
![Display](https://img.shields.io/badge/Display-Seven_Segment-yellow)
![Architecture](https://img.shields.io/badge/Architecture-Hierarchical-lightgrey)

## Overview

This project demonstrates the integration of combinational digital circuit building blocks using Verilog HDL and the Xilinx Artix-7 FPGA on the Digilent Nexys A7-100T development board.

The laboratory introduces parameterized priority encoders, binary decoders, hexadecimal-to-seven-segment converters, and display selection circuitry.

The project consists of three progressively integrated hardware implementations:

1. A 16-input priority encoder with hexadecimal display output.
2. A rudimentary seven-segment display driver with selectable digit positioning.
3. An integrated digital calculator with Binary Coded Decimal output displayed through the seven-segment driver.

The final calculator reuses arithmetic and binary-to-BCD conversion modules developed in previous laboratory assignments.

Developed as part of ECE 3300 at California State Polytechnic University, Pomona.

---

## Objectives

- Understand priority encoder architecture.
- Implement parameterized combinational circuits.
- Utilize binary decoders for hardware selection.
- Convert hexadecimal values into seven-segment control signals.
- Understand active-low hardware interfaces.
- Develop a reusable seven-segment display driver.
- Implement manual seven-segment digit selection.
- Integrate previously developed arithmetic modules.
- Utilize BCD conversion for decimal output representation.
- Apply hierarchical Verilog design.
- Understand the foundation of display multiplexing.
- Interface FPGA switches, LEDs, and seven-segment displays.

---

## Technologies Used

### Software

- Xilinx Vivado 2022.2
- Verilog HDL
- RTL Design
- Vivado Behavioral Simulation
- Vivado Synthesis
- Vivado Implementation
- Xilinx Design Constraints (XDC)
- Vivado Hardware Manager

### Hardware

- Digilent Nexys A7-100T development board
- Xilinx Artix-7 FPGA
- Sixteen onboard slide switches
- Sixteen onboard LEDs
- Eight-digit seven-segment display
- USB programming interface

---

## Technical Specifications

| Parameter | Specification |
|---|---|
| FPGA family | Xilinx Artix-7 |
| Development board | Nexys A7-100T |
| FPGA device | xc7a100tcsg324-1 |
| Language | Verilog HDL |
| Development environment | Vivado 2022.2 |
| Logic type | Combinational |
| Design methodology | Hierarchical and parameterized |
| Priority encoder | 16-to-4 |
| Binary decoder | 3-to-8 |
| Seven-segment encoder input | 4 bits |
| Segment output | 7 bits |
| Digit activation output | 8 bits |
| Decimal point control | 1 bit |
| Calculator operand width | 4 bits |
| Calculator BCD result | 12 bits |
| Digit-selection multiplexer | 4-to-1, 4-bit |
| Display selection | Manual |
| Clock requirement | None |
| Reset requirement | None |

---

## Project Architecture

```mermaid
flowchart TD
    A["Lab 03"] --> B["Part 1: Priority Encoder"]
    A --> C["Part 2: Display Driver"]
    A --> D["Part 3: Integrated Calculator"]

    B --> E["Priority Encoder Generic"]
    B --> F["Hex-to-Seven-Segment"]

    C --> G["Binary Decoder"]
    C --> H["Seven-Segment Driver"]
    H --> F

    D --> I["Arithmetic Calculator"]
    D --> J["Digit-Selection MUX"]
    D --> H

    I --> K["Adder/Subtractor"]
    I --> L["CSA Multiplier"]
    I --> M["Binary-to-BCD Converter"]
```

The project demonstrates the integration of reusable combinational hardware modules into increasingly complex digital systems.

---

# Part 1 | Priority Encoder and Hexadecimal Display

## Overview

A priority encoder converts multiple input signals into a binary code corresponding to the highest-priority asserted input.

The first laboratory implementation uses a sixteen-input priority encoder connected to the FPGA slide switches.

The encoder produces a four-bit hexadecimal value identifying the highest-numbered active switch.

This value is converted into seven-segment control signals and displayed on a single digit.

---

## Parameterized Priority Encoder

The priority_encoder_generic module supports a configurable number of input signals.

The module uses a Verilog parameter to determine the input width and the logarithmic output width.

### Port Configuration

| Signal | Direction | Width | Description |
|---|---|---|---|
| w | Input | N bits | Encoder input signals |
| z | Output | 1 bit | Valid input indicator |
| y | Output | clog2(N) bits | Highest asserted input index |

### Priority Logic

The encoder evaluates its input signals from the lowest index to the highest index.

Whenever an asserted input is encountered, its index is assigned to the output.

Because the loop continues through all input positions, the highest asserted input index takes precedence.

```verilog
assign z = |w;

integer k;

always @(w)
begin
    y = 'bx;

    for (k = 0; k < N; k = k + 1)
        if (w[k])
            y = k;
end
```

The reduction OR operation produces a valid-input indicator whenever at least one input is asserted.

If no inputs are asserted, the encoded output is unspecified in simulation.

---

## 16-to-4 Encoder Configuration

The top-level test system configures the encoder for sixteen inputs.

```verilog
priority_encoder_generic #(.N(16)) PE(
    .w(sw),
    .z(),
    .y(y)
);
```

Sixteen input switches require four output bits because:

$$
\log_2(16)=4
$$

SW15 has the highest priority, while SW0 has the lowest priority.

The valid-input output is intentionally left unconnected in the retained top-level implementation.

## Expected Priority Encoder Results

| Active Switches | Highest Priority | Encoded Binary | Display |
|---|---|---|---|
| SW0 | SW0 | 0000 | 0 |
| SW1 | SW1 | 0001 | 1 |
| SW3 | SW3 | 0011 | 3 |
| SW5 | SW5 | 0101 | 5 |
| SW9 | SW9 | 1001 | 9 |
| SW10 | SW10 | 1010 | A |
| SW12 | SW12 | 1100 | C |
| SW15 | SW15 | 1111 | F |
| SW2, SW7 | SW7 | 0111 | 7 |
| SW0, SW5, SW12 | SW12 | 1100 | C |
| All switches active | SW15 | 1111 | F |
| No switches active | None | Unspecified | Unspecified |

These values represent expected functional behavior derived from the priority encoder implementation.

---

# Hexadecimal-to-Seven-Segment Converter

## Overview

The hex2sseg module converts a four-bit hexadecimal input into seven control signals corresponding to the seven segments of a numerical display.

The seven-segment outputs are arranged in the following order:

```text
sseg[6:0] = gfedcba
```

The Nexys A7 display uses active-low segment control signals.

A logic zero illuminates the corresponding segment, while a logic one turns it off.

## Seven-Segment Layout

```text
      a
    -----
 f |     | b
   |  g  |
    -----
 e |     | c
   |     |
    -----
      d
```

## Port Configuration

| Signal | Direction | Width | Description |
|---|---|---|---|
| hex | Input | 4 bits | Hexadecimal value |
| sseg | Output | 7 bits | Active-low segment controls |

## Original Segment Encoding Table

| Hexadecimal | Binary Input | Segment Output (gfedcba) |
|---|---|---|
| 0 | 0000 | 1000000 |
| 1 | 0001 | 1111001 |
| 2 | 0010 | 0100100 |
| 3 | 0011 | 0110000 |
| 4 | 0100 | 0011001 |
| 5 | 0101 | 0010010 |
| 6 | 0110 | 0000010 |
| 7 | 0111 | 1111000 |
| 8 | 1000 | 0000000 |
| 9 | 1001 | 0010000 |
| A | 1010 | 0001000 |
| b | 1011 | 0000011 |
| C | 1100 | 1000110 |
| d | 1101 | 0100001 |
| E | 1110 | 0000110 |
| F | 1111 | 0001110 |

The original module uses behavioral modeling and a case statement to map each hexadecimal value to its corresponding segment pattern.

All sixteen known four-bit input combinations are represented in the case statement.

---

## Priority Encoder Test System

The prior_encoder_test module integrates the parameterized priority encoder with the hexadecimal-to-seven-segment converter.

### Top-Level Interface

| Signal | Direction | Width | Description |
|---|---|---|---|
| sw | Input | 16 bits | Physical switch inputs |
| sseg | Output | 7 bits | Segment controls |
| an | Output | 8 bits | Active-low digit selection |
| dp | Output | 1 bit | Decimal point control |

### Module Integration

```verilog
wire [3:0] y;

priority_encoder_generic #(.N(16)) PE(
    .w(sw),
    .z(),
    .y(y)
);

hex2sseg HEX(
    .hex(y),
    .sseg(sseg)
);

assign an = 8'b11111110;
assign dp = 1'b1;
```

The encoder generates the hexadecimal value, which is subsequently converted into the seven-segment pattern.

The fixed anode assignment enables digit zero.

The decimal point is disabled using its active-low control signal.

## Part 1 Block Diagram

```mermaid
flowchart LR
    SW["SW15-SW0"] --> PE["16-to-4 Priority Encoder"]
    PE -->|"4-bit Encoded Value"| HEX["Hex-to-Seven-Segment"]
    HEX -->|"sseg[6:0]"| DISP["Seven-Segment Display"]

    AN["Fixed Anode Selection"] --> DISP
    DP["Decimal Point Disabled"] --> DISP
```

## Part 1 Board Configuration

| Board Component | Verilog Signal | Function |
|---|---|---|
| SW0-SW15 | sw[15:0] | Priority encoder inputs |
| CA-CG | sseg[6:0] | Seven-segment controls |
| AN0-AN7 | an[7:0] | Digit activation |
| DP | dp | Decimal point control |

The segment-control signal uses the gfedcba ordering, with bit zero corresponding to segment a.

---

# Part 2 | Rudimentary Seven-Segment Display Driver

## Overview

The second part introduces a reusable display driver that controls both the numerical value and physical location of an active seven-segment digit.

The driver combines a parameterized binary decoder and the hexadecimal-to-seven-segment converter developed in Part 1.

Unlike a continuously refreshed display controller, this implementation activates only one selected digit at a time.

No clock signal or automatic scanning circuit is required.

---

## Parameterized Binary Decoder

The decoder_generic module converts an N-bit binary input into a one-hot output containing 2^N signals.

### Port Configuration

| Signal | Direction | Width | Description |
|---|---|---|---|
| w | Input | N bits | Binary selection input |
| en | Input | 1 bit | Decoder enable |
| y | Output | 2^N bits | One-hot decoder output |

### Original Decoder Logic

```verilog
always @(w, en)
begin
    y = 'b0;

    if (en)
        y[w] = 1'b1;
    else
        y = 'b0;
end
```

When enabled, the decoder asserts the output bit corresponding to the binary input value.

All remaining output bits are zero.

When disabled, all output bits remain zero.

The default parameter value of N = 3 produces a three-to-eight decoder.

---

## Active-Low Anode Control

The generic decoder produces active-high one-hot outputs.

However, the physical seven-segment anodes on the Nexys A7 are active-low.

The display driver therefore inverts the decoder output.

```verilog
assign AN = ~digit;
```

This ensures that the selected anode receives a logic zero, while all remaining anodes receive logic one.

The active-low anode configuration enables exactly one display digit at a time.

### Digit Selection Table

The driver uses an ascending-index output declaration, AN[0:7].

| active_digit | Enabled Anode | AN[0:7] |
|---|---|---|
| 000 | AN0 | 01111111 |
| 001 | AN1 | 10111111 |
| 010 | AN2 | 11011111 |
| 011 | AN3 | 11101111 |
| 100 | AN4 | 11110111 |
| 101 | AN5 | 11111011 |
| 110 | AN6 | 11111101 |
| 111 | AN7 | 11111110 |

The table follows the ascending bit-index convention used in the retained driver source.

Physical XDC port mappings must preserve the corresponding anode indices.

---

## First Seven-Segment Driver

The first_sseg_driver module provides a reusable interface for controlling a selected display digit.

### Port Configuration

| Signal | Direction | Width | Description |
|---|---|---|---|
| active_digit | Input | 3 bits | Selected display position |
| num | Input | 4 bits | Numerical value |
| DP_ctrl | Input | 1 bit | Decimal point request |
| sseg | Output | 7 bits | Active-low segment controls |
| AN | Output | 8 bits | Active-low anode selection |
| DP | Output | 1 bit | Active-low decimal point |

### Decoder Integration

```verilog
wire [0:7] digit;

decoder_generic DEC(
    .w(active_digit),
    .en(1'b1),
    .y(digit)
);
```

The decoder is permanently enabled and generates a one-hot representation of the selected display digit.

### Numerical Conversion

```verilog
hex2sseg HEX(
    .hex(num),
    .sseg(sseg)
);
```

The hexadecimal converter generates the segment pattern independently of the selected display position.

### Output Control

```verilog
assign AN = ~digit;
assign DP = ~DP_ctrl;
```

Both the anode outputs and decimal point control are inverted to accommodate the active-low hardware interface.

### Decimal Point Behavior

| DP_ctrl | DP | Decimal Point |
|---|---|---|
| 0 | 1 | OFF |
| 1 | 0 | ON |

---

## Seven-Segment Driver Block Diagram

```mermaid
flowchart LR
    A["active_digit[2:0]"] --> DEC["3-to-8 Decoder"]
    DEC --> INV["Bitwise NOT"]
    INV --> AN["AN[0:7]"]

    N["num[3:0]"] --> HEX["Hex-to-Seven-Segment"]
    HEX --> SSEG["sseg[6:0]"]

    D["DP_ctrl"] --> DPINV["NOT"]
    DPINV --> DP["DP"]
```

The architecture separates digit positioning, numerical encoding, and decimal point control into independent combinational signal paths.

---

# Seven-Segment Driver Test System

## Overview

The first_sseg_driver_test module demonstrates the display driver's functionality.

A three-bit input X determines both the selected digit position and the numerical value displayed at that position.

The three-bit input is extended to four bits before being passed to the hexadecimal converter.

### Original Module Integration

```verilog
first_sseg_driver DRIVER(
    .active_digit(X),
    .num({1'b0, X}),
    .DP_ctrl(1'b0),
    .sseg(sseg),
    .AN(AN),
    .DP(DP)
);
```

The concatenation operation converts the three-bit input into a four-bit unsigned numerical value.

The decimal point remains disabled throughout the demonstration.

---

## Part 2 Test System Block Diagram

```mermaid
flowchart LR
    X["SW2-SW0"] --> A["active_digit"]
    X --> Z["Zero Extend to 4 Bits"]

    A --> DRIVER["First SSEG Driver"]
    Z --> DRIVER
    C["DP_ctrl = 0"] --> DRIVER

    DRIVER --> AN["Anode Selection"]
    DRIVER --> SSEG["Segment Controls"]
    DRIVER --> DP["Decimal Point"]
```

## Part 2 Board Configuration

| Board Component | Verilog Signal | Function |
|---|---|---|
| SW0-SW2 | X[2:0] | Numerical value and digit selection |
| CA-CG | sseg[6:0] | Seven-segment controls |
| AN0-AN7 | AN[0:7] | Active digit selection |
| DP | DP | Decimal point control |

## Expected Hardware Results

| SW2 | SW1 | SW0 | Active Digit | Displayed Value |
|---|---|---|---|---|
| 0 | 0 | 0 | Digit 0 | 0 |
| 0 | 0 | 1 | Digit 1 | 1 |
| 0 | 1 | 0 | Digit 2 | 2 |
| 0 | 1 | 1 | Digit 3 | 3 |
| 1 | 0 | 0 | Digit 4 | 4 |
| 1 | 0 | 1 | Digit 5 | 5 |
| 1 | 1 | 0 | Digit 6 | 6 |
| 1 | 1 | 1 | Digit 7 | 7 |

Changing the input from zero through seven activates each display digit in sequence.

Only the selected digit is illuminated at any given instant.

---

## Persistence of Vision and Display Multiplexing

### Laboratory Discussion

What happens if the input X changes rapidly, approximately thirty times per second or more?

Rapidly changing the selected digit creates the foundation for multiplexed seven-segment displays.

When display digits are activated sufficiently quickly and repeatedly, the human visual system can perceive multiple digits as being illuminated simultaneously.

However, changing the selection thirty times per second across eight digits results in a refresh rate of only 3.75 times per second per digit.

This would generally produce visible flickering.

A higher switching frequency is required to create a stable multi-digit display.

This principle establishes the foundation for the automatic seven-segment display drivers developed in subsequent laboratories.

The current implementation does not contain an automatic refresh counter or clock-driven scanning mechanism.

---

# Part 3 | Digital Calculator with Seven-Segment Display

## Overview

The third part integrates the rudimentary seven-segment display driver with the arithmetic calculator and binary-to-BCD converter developed in previous laboratories.

The calculator performs four-bit addition, subtraction, and multiplication.

Its arithmetic result is converted into three four-bit BCD digits.

A parameterized four-to-one multiplexer selects one of these digits for display.

The selected digit is displayed at one of the four upper seven-segment display positions.

---

## Arithmetic Calculator

The retained simple_calc module integrates the following arithmetic components:

- Four-bit adder/subtractor
- Four-bit carry-save array multiplier
- Eight-bit arithmetic result multiplexer
- Negative-result detection
- Magnitude processing
- Eight-bit binary-to-BCD converter

### Operation Selection

| op_sel[1] | op_sel[0] | Operation |
|---|---|---|
| 0 | 0 | Addition |
| 0 | 1 | Subtraction |
| 1 | 0 | Multiplication |
| 1 | 1 | Multiplication |

The adder/subtractor and multiplier operate concurrently.

The eight-bit multiplexer selects the desired arithmetic result.

---

## Retained Calculator Improvements

The original calculator implementation has been extended from the previous laboratory assignments.

The retained Lab 03 version detects negative subtraction through an unsigned operand comparison.

```verilog
assign negative = (op_sel == 2'b01) && (x < y);
```

This approach determines whether subtraction should produce a negative result by comparing the original operands.

Unlike sign-bit-only detection, this comparison distinguishes the ordering of unsigned four-bit operands across their full input range.

The magnitude is processed using:

```verilog
assign magnitude = negative
    ? {4'b0000, (~sum + 1'b1)}
    : binary_result;
```

The resulting unsigned magnitude is passed to the BCD converter.

The source code is retained without modification.

### Arithmetic Characteristics

- Addition uses the lower four bits of the adder result.
- Addition carry is exposed separately through carry_out.
- Subtraction magnitude is derived from the four-bit arithmetic result.
- Negative subtraction is detected through unsigned operand comparison.
- Multiplication produces a full eight-bit unsigned product.
- Signed overflow is generated by the adder/subtractor.
- Carry and overflow remain associated with the adder/subtractor during multiplication.

The final seven-segment calculator does not expose the negative indicator as a physical output.

Consequently, its display presents the selected magnitude digit without a negative sign.

This is consistent with the laboratory's focus on unsigned numerical display.

---

## Binary-to-BCD Conversion

The calculator reuses the bin2bcd and add_3 modules from Lab 02.

The converter implements the double dabble algorithm using seven interconnected conditional add-3 correction modules.

### BCD Digit Organization

| Result Bits | Decimal Digit |
|---|---|
| result[3:0] | Ones |
| result[7:4] | Tens |
| result[11:8] | Hundreds |

The retained add_3 implementation uses combinational if/else statements to perform the conditional correction.

```verilog
always @(*)
begin
    if (A >= 5 && A <= 9)
        S = A + 3;
    else if (A <= 4)
        S = A;
    else
        S = 4'bxxxx;
end
```

This differs in coding style from the earlier case-based implementation while retaining the intended add-3 behavior.

The BCD conversion occurs within simple_calc, so the integrated display module receives the twelve-bit BCD result directly.

No additional external BCD converter is required at the display integration level.

---

# Parameterized Digit-Selection Multiplexer

## Overview

The mux_4x1_nbit module selects one of four input buses.

Its input width is controlled by the parameter N.

The calculator configures this parameter to four bits so that each multiplexer input represents one BCD digit.

## Port Configuration

| Signal | Direction | Width | Description |
|---|---|---|---|
| w0 | Input | N bits | First input |
| w1 | Input | N bits | Second input |
| w2 | Input | N bits | Third input |
| w3 | Input | N bits | Fourth input |
| s | Input | 2 bits | Input selection |
| f | Output | N bits | Selected output |

### Original Multiplexer Logic

```verilog
always @(w0, w1, w2, w3, s)
begin
    case(s)
        2'b00: f = w0;
        2'b01: f = w1;
        2'b10: f = w2;
        2'b11: f = w3;
        default: f = 'bx;
    endcase
end
```

The active implementation utilizes behavioral modeling and a case statement.

The source also retains commented alternative dataflow and behavioral modeling approaches for educational reference.

---

# Integrated Calculator Display System

## Top-Level Module

The simple_calc_first_sseg module integrates the arithmetic calculator, digit-selection multiplexer, and seven-segment driver.

This module represents the final hardware implementation of Lab 03.

### Top-Level Interface

| Signal | Direction | Width | Description |
|---|---|---|---|
| X | Input | 4 bits | First arithmetic operand |
| Y | Input | 4 bits | Second arithmetic operand |
| digit_sel | Input | 2 bits | Display digit selection |
| op_sel | Input | 2 bits | Arithmetic operation |
| sseg | Output | 7 bits | Segment controls |
| AN | Output | 8 bits | Active-low digit selection |
| DP | Output | 1 bit | Decimal point control |
| carry_out | Output | 1 bit | Carry or no-borrow indicator |
| overflow | Output | 1 bit | Signed arithmetic overflow |

### Internal Signals

```verilog
wire [11:0] bcd_result;
wire [3:0] selected_digit;
wire negative;
```

| Signal | Width | Function |
|---|---|---|
| bcd_result | 12 bits | Three-digit calculator result |
| selected_digit | 4 bits | Selected BCD digit |
| negative | 1 bit | Internal negative subtraction indicator |

---

## Calculator Integration

```verilog
simple_calc CALC(
    .x(X),
    .y(Y),
    .op_sel(op_sel),
    .result(bcd_result),
    .negative(negative),
    .carry_out(carry_out),
    .overflow(overflow)
);
```

The calculator receives the arithmetic operands and operation selection signal.

Its BCD result is forwarded to the digit-selection multiplexer.

The negative indicator is connected to an internal wire but is not routed to the final display.

---

## Digit Multiplexer Integration

```verilog
mux_4x1_nbit #(.N(4)) MUX(
    .w0(bcd_result[3:0]),
    .w1(bcd_result[7:4]),
    .w2(bcd_result[11:8]),
    .w3(4'b0000),
    .s(digit_sel),
    .f(selected_digit)
);
```

The first three multiplexer inputs receive the individual BCD digits.

The fourth multiplexer input is connected to a constant zero.

### Multiplexer Input Assignments

| digit_sel | Selected Input | Numerical Output |
|---|---|---|
| 00 | w0 | Ones digit |
| 01 | w1 | Tens digit |
| 10 | w2 | Hundreds digit |
| 11 | w3 | Constant zero |

The fourth display position therefore displays zero rather than being blanked.

---

## Display Driver Integration

```verilog
first_sseg_driver DRIVER(
    .active_digit({1'b1, digit_sel}),
    .num(selected_digit),
    .DP_ctrl(1'b0),
    .sseg(sseg),
    .AN(AN),
    .DP(DP)
);
```

The digit-selection signal is concatenated with a leading logic one.

This restricts the selectable display positions to digits four through seven.

### Display Position Mapping

| digit_sel | active_digit | Display Position | Value |
|---|---|---|---|
| 00 | 100 | Digit 4 | Ones |
| 01 | 101 | Digit 5 | Tens |
| 10 | 110 | Digit 6 | Hundreds |
| 11 | 111 | Digit 7 | Zero |

The same digit-selection input controls both the multiplexer and the selected physical display position.

This ensures that each decimal digit is displayed at its corresponding location.

---

## Part 3 System Block Diagram

```mermaid
flowchart TD
    X["X[3:0]"] --> CALC["Simple Calculator"]
    Y["Y[3:0]"] --> CALC
    OP["op_sel[1:0]"] --> CALC

    CALC --> CO["Carry Out"]
    CALC --> OV["Overflow"]

    CALC -->|"BCD[3:0]"| MUX["4-to-1 Multiplexer"]
    CALC -->|"BCD[7:4]"| MUX
    CALC -->|"BCD[11:8]"| MUX
    ZERO["Constant 0000"] --> MUX

    SEL["digit_sel[1:0]"] --> MUX
    SEL --> EXT["Concatenate Leading 1"]

    MUX -->|"Selected Digit"| DRIVER["First SSEG Driver"]
    EXT -->|"Active Digit"| DRIVER

    DP["Decimal Point Disabled"] --> DRIVER

    DRIVER --> SSEG["sseg[6:0]"]
    DRIVER --> AN["AN[0:7]"]
    DRIVER --> DPO["DP"]
```

The complete architecture demonstrates the integration of digital arithmetic, BCD conversion, parameterized multiplexing, binary decoding, and physical display control.

---

# FPGA Hardware Implementation

## Part 3 Board Configuration

| Board Component | Verilog Signal | Function |
|---|---|---|
| SW0-SW3 | X[3:0] | First arithmetic operand |
| SW4-SW7 | Y[3:0] | Second arithmetic operand |
| SW8-SW9 | digit_sel[1:0] | BCD digit selection |
| SW14-SW15 | op_sel[1:0] | Arithmetic operation |
| CA-CG | sseg[6:0] | Seven-segment controls |
| AN0-AN7 | AN[0:7] | Display digit activation |
| DP | DP | Decimal point control |
| LED14 | carry_out | Carry or no-borrow indicator |
| LED15 | overflow | Signed overflow indicator |

The assignments above follow the original laboratory specifications.

The project-specific XDC files must use the exact port names and capitalization associated with the selected top-level module.

---

## Operation Selection

| SW15 | SW14 | Operation |
|---|---|---|
| LOW | LOW | Addition |
| LOW | HIGH | Subtraction |
| HIGH | LOW | Multiplication |
| HIGH | HIGH | Multiplication |

## Display Digit Selection

| SW9 | SW8 | Active Digit | Displayed Value |
|---|---|---|---|
| LOW | LOW | Digit 4 | Ones |
| LOW | HIGH | Digit 5 | Tens |
| HIGH | LOW | Digit 6 | Hundreds |
| HIGH | HIGH | Digit 7 | Zero |

---

# Expected Hardware Demonstrations

## Example 1: Addition

Consider the operation:

$$
5+6=11
$$

The expected packed BCD result is:

```text
Hundreds     Tens       Ones
  0000       0001       0001
```

| Digit Selection | Active Digit | Display |
|---|---|---|
| 00 | Digit 4 | 1 |
| 01 | Digit 5 | 1 |
| 10 | Digit 6 | 0 |
| 11 | Digit 7 | 0 |

## Example 2: Subtraction

Consider the operation:

$$
9-4=5
$$

The expected packed BCD result is:

```text
Hundreds     Tens       Ones
  0000       0000       0101
```

| Digit Selection | Active Digit | Display |
|---|---|---|
| 00 | Digit 4 | 5 |
| 01 | Digit 5 | 0 |
| 10 | Digit 6 | 0 |
| 11 | Digit 7 | 0 |

## Example 3: Multiplication

Consider the operation:

$$
12 \times 13 = 156
$$

The expected packed BCD result is:

```text
Hundreds     Tens       Ones
  0001       0101       0110
```

| Digit Selection | Active Digit | Display |
|---|---|---|
| 00 | Digit 4 | 6 |
| 01 | Digit 5 | 5 |
| 10 | Digit 6 | 1 |
| 11 | Digit 7 | 0 |

Although the arithmetic result contains multiple decimal digits, the display driver illuminates only one selected position at a time.

---

## Example 4: Maximum Unsigned Multiplication

$$
15 \times 15 = 225
$$

### Operand Configuration

```text
X = 1111
Y = 1111
```

Set SW0 through SW7 to the HIGH position.

Set SW15 to HIGH to select multiplication.

### Expected BCD Representation

```text
0010 0010 0101
```

### Expected Display Results

| SW9 | SW8 | Display Position | Value |
|---|---|---|---|
| 0 | 0 | Digit 4 | 5 |
| 0 | 1 | Digit 5 | 2 |
| 1 | 0 | Digit 6 | 2 |
| 1 | 1 | Digit 7 | 0 |

The carry and overflow flags continue to originate from the adder/subtractor.

These flags should not be interpreted as indicators of multiplier overflow.

---

## Arithmetic Verification Summary

| Operation | X | Y | Expected Magnitude | Hundreds | Tens | Ones |
|---|---|---|---|---|---|---|
| Addition | 2 | 3 | 5 | 0 | 0 | 5 |
| Addition | 5 | 6 | 11 | 0 | 1 | 1 |
| Addition | 7 | 8 | 15 | 0 | 1 | 5 |
| Subtraction | 9 | 4 | 5 | 0 | 0 | 5 |
| Subtraction | 5 | 5 | 0 | 0 | 0 | 0 |
| Subtraction | 3 | 5 | 2 | 0 | 0 | 2 |
| Multiplication | 5 | 5 | 25 | 0 | 2 | 5 |
| Multiplication | 9 | 5 | 45 | 0 | 4 | 5 |
| Multiplication | 15 | 10 | 150 | 1 | 5 | 0 |
| Multiplication | 12 | 13 | 156 | 1 | 5 | 6 |
| Multiplication | 15 | 15 | 225 | 2 | 2 | 5 |

The negative subtraction example displays the result magnitude because the final display module does not expose the negative sign.

These values represent calculated functional expectations rather than newly captured hardware measurements.

---

# Hierarchical Module Organization

## Final Calculator Hierarchy

```mermaid
flowchart TD
    TOP["simple_calc_first_sseg"] --> CALC["simple_calc"]
    TOP --> DMUX["mux_4x1_nbit"]
    TOP --> DRIVER["first_sseg_driver"]

    DRIVER --> DEC["decoder_generic"]
    DRIVER --> HEX["hex2sseg"]

    CALC --> ADD["adder_subtractor"]
    CALC --> CSA["csa_multiplier"]
    CALC --> AMUX["mux_2x1_8bit"]
    CALC --> BCD["bin2bcd"]

    ADD --> RCA["rca_nbit"]
    RCA --> FA["full_adder"]

    CSA --> MQ["mq_4bit"]
    CSA --> FA

    FA --> HA["half_adder"]
    BCD --> A3["add_3"]
```

## Independent Demonstration Modules

```mermaid
flowchart TD
    A["prior_encoder_test"] --> B["priority_encoder_generic"]
    A --> C["hex2sseg"]

    D["first_sseg_driver_test"] --> E["first_sseg_driver"]
    E --> F["decoder_generic"]
    E --> C
```

The laboratory provides three independent top-level designs that share reusable lower-level hardware modules.

---

# Repository Structure

```text
03-Combinational-Circuit-Building-Blocks/
|
|-- README.md
|
|-- priority_encoder_generic.v
|-- prior_encoder_test.v
|-- hex2sseg.v
|
|-- decoder_generic.v
|-- first_sseg_driver.v
|-- first_sseg_driver_test.v
|
|-- simple_calc_first_sseg.v
|-- mux_4x1_nbit.v
|-- simple_calc.v
|
|-- add_3.v
|-- bin2bcd.v
|-- adder_subtractor.v
|-- csa_multiplier.v
|-- full_adder.v
|-- half_adder.v
|-- mq_4bit.v
|-- mux_2x1_8bit.v
`-- rca_nbit.v
```

---

## Source Code Documentation

### Part 1: Priority Encoder

| File | Description |
|---|---|
| [priority_encoder_generic.v](./priority_encoder_generic.v) | Parameterized priority encoder |
| [prior_encoder_test.v](./prior_encoder_test.v) | Priority encoder hardware demonstration |
| [hex2sseg.v](./hex2sseg.v) | Hexadecimal-to-seven-segment converter |

### Part 2: Display Driver

| File | Description |
|---|---|
| [decoder_generic.v](./decoder_generic.v) | Parameterized binary decoder |
| [first_sseg_driver.v](./first_sseg_driver.v) | Active-low seven-segment display driver |
| [first_sseg_driver_test.v](./first_sseg_driver_test.v) | Display position and numerical output demonstration |

### Part 3: Calculator Integration

| File | Description |
|---|---|
| [simple_calc_first_sseg.v](./simple_calc_first_sseg.v) | Final integrated calculator and display system |
| [mux_4x1_nbit.v](./mux_4x1_nbit.v) | Parameterized BCD digit-selection multiplexer |
| [simple_calc.v](./simple_calc.v) | Integrated arithmetic and BCD calculator |

### Supporting Arithmetic Modules

| File | Description |
|---|---|
| [add_3.v](./add_3.v) | Conditional BCD correction |
| [bin2bcd.v](./bin2bcd.v) | Eight-bit binary-to-BCD converter |
| [adder_subtractor.v](./adder_subtractor.v) | Parameterized addition and subtraction |
| [csa_multiplier.v](./csa_multiplier.v) | Four-bit carry-save array multiplier |
| [full_adder.v](./full_adder.v) | Single-bit full adder |
| [half_adder.v](./half_adder.v) | Single-bit half adder |
| [mq_4bit.v](./mq_4bit.v) | Partial-product generation |
| [mux_2x1_8bit.v](./mux_2x1_8bit.v) | Eight-bit arithmetic result selection |
| [rca_nbit.v](./rca_nbit.v) | Parameterized ripple-carry adder |

All eighteen available original Verilog source files are retained.

Filename suffixes associated with duplicate downloads have been removed for organization, without modifying the source code.

Several supporting modules originate from instructor-provided starter code and previous laboratory implementations.

---

# Build and Run

## Requirements

- Xilinx Vivado 2022.2
- Digilent Nexys A7-100T development board
- USB programming cable
- Included Verilog design sources
- Compatible Nexys A7-100T XDC constraints

## Part 1: Priority Encoder

1. Open Vivado.
2. Create a new RTL project.
3. Select xc7a100tcsg324-1 as the target device.
4. Add priority_encoder_generic.v.
5. Add hex2sseg.v.
6. Add prior_encoder_test.v.
7. Set prior_encoder_test as the top-level module.
8. Configure the XDC constraints for switches, segment controls, anodes, and decimal point.
9. Run synthesis and implementation.
10. Generate the bitstream.
11. Program the FPGA.
12. Activate different switches and observe the highest asserted input index.

## Part 2: Seven-Segment Driver

1. Add decoder_generic.v.
2. Add hex2sseg.v.
3. Add first_sseg_driver.v.
4. Add first_sseg_driver_test.v.
5. Set first_sseg_driver_test as the top-level module.
6. Configure the XDC constraints for the three-bit X input and display outputs.
7. Generate the bitstream.
8. Program the FPGA.
9. Change X from zero through seven.
10. Observe the corresponding display position and numerical value.

## Part 3: Integrated Calculator

1. Add all required arithmetic and display modules.
2. Set simple_calc_first_sseg as the top-level module.
3. Configure the XDC constraints using the documented Part 3 board assignments.
4. Run synthesis.
5. Run implementation.
6. Generate the bitstream.
7. Connect the Nexys A7-100T.
8. Open Vivado Hardware Manager.
9. Program the FPGA.
10. Configure operands X and Y.
11. Select the arithmetic operation.
12. Select the desired BCD digit.
13. Observe the corresponding seven-segment output.
14. Observe the carry and overflow indicators.

Each laboratory part uses a different top-level interface.

The XDC constraints must be configured to match the selected implementation.

The original project-specific constraint files are not included in the currently retained source collection.

---

# Functional Validation

The original laboratory assignment received full academic credit.

The available source files include all three laboratory demonstration modules and their supporting combinational circuit dependencies.

Static source review covers:

- Parameterized priority encoder logic
- Highest asserted input selection
- Hexadecimal segment encoding
- Parameterized one-hot decoder operation
- Active-low anode control
- Decimal point inversion
- Independent digit and numerical selection
- Arithmetic module integration
- Binary-to-BCD conversion
- Parameterized BCD digit multiplexing
- Manual display position selection
- Carry and signed overflow outputs

The modules named prior_encoder_test and first_sseg_driver_test are synthesizable hardware demonstration systems rather than simulation-only testbenches.

The documented numerical examples and display patterns represent expected functional results.

No new Vivado behavioral simulation, synthesis report, timing analysis, or physical hardware verification has been performed for this portfolio.

---

# Engineering Skills Demonstrated

## Digital Logic Design

- Priority encoder architecture
- Binary decoder architecture
- One-hot signal generation
- Multiplexer design
- Combinational logic
- Hexadecimal encoding
- Binary Coded Decimal representation
- Active-low signal control

## Verilog HDL

- Parameterized module design
- Behavioral modeling
- Structural modeling
- Hierarchical RTL design
- Case statements
- Conditional logic
- Combinational always blocks
- Named port connections
- Generate statements
- Reduction operators
- Concatenation
- Multi-bit signal buses
- Module reuse

## FPGA Hardware Development

- Physical switch interfacing
- Seven-segment display interfacing
- Anode selection
- Segment encoding
- Decimal point control
- FPGA pin configuration
- Arithmetic datapath integration
- Hardware demonstration systems
- Vivado synthesis and implementation

## Engineering Practices

- Modular architecture
- Reusable digital hardware
- Parameterization
- Hardware abstraction
- Functional decomposition
- System integration
- Technical documentation
- Source code organization

---

# Relationship to Previous Laboratories

```mermaid
flowchart LR
    A["Lab 00: Multiplexers"] --> B["Lab 01: Arithmetic Calculator"]
    B --> C["Lab 02: Binary-to-BCD"]
    C --> D["Lab 03: Display Integration"]
    D --> E["Automatic Display Multiplexing"]
```

Lab 00 introduced multiplexer design and hierarchical module construction.

Lab 01 introduced arithmetic circuits, including addition, subtraction, and multiplication.

Lab 02 introduced binary-to-BCD conversion for decimal numerical representation.

Lab 03 combines these previously developed components with priority encoders, binary decoders, and seven-segment display drivers.

The display driver provides the foundation for future automatic refresh and multi-digit display systems.

---

## Applications

The concepts demonstrated in this laboratory are relevant to:

- Digital calculators
- Digital clocks
- Stopwatch and timer systems
- Numerical instrumentation
- FPGA-based user interfaces
- Interrupt priority systems
- Hardware address decoding
- Processor datapaths
- Embedded display controllers
- Digital measurement systems

---

## Academic Context

| Category | Information |
|---|---|
| University | Cal Poly Pomona |
| Course | ECE 3300 |
| Laboratory | Lab 03 |
| Topic | Combinational-Circuit Building Blocks |
| Platform | Artix-7 FPGA |
| Design | Priority Encoder, Display Driver, and Calculator |
| Academic Result | Full Credit |

## Acknowledgments

Developed as part of ECE 3300 coursework at California State Polytechnic University, Pomona.

The original laboratory instructions, parameterized building blocks, arithmetic starter modules, and supporting instructional materials were provided by the course instructor.

The calculator and display integration incorporate concepts developed throughout previous laboratory assignments.

The hardware platform is provided by Digilent, utilizing Xilinx Artix-7 FPGA technology.

Original academic implementations are preserved for engineering portfolio documentation.

---

## Navigation

[Previous Lab: Binary-to-BCD Converter](../02-Binary-to-BCD-Converter/README.md)

[Return to Artix-7 FPGA Digital Design Portfolio](../README.md)
