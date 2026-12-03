
# Lab 02 | Binary-to-BCD Converter and Digital Calculator

![FPGA](https://img.shields.io/badge/FPGA-Artix--7-blue)
![Board](https://img.shields.io/badge/Board-Nexys_A7--100T-green)
![Language](https://img.shields.io/badge/Language-Verilog_HDL-orange)
![IDE](https://img.shields.io/badge/IDE-Vivado_2022.2-red)
![Algorithm](https://img.shields.io/badge/Algorithm-Double_Dabble-purple)
![Design](https://img.shields.io/badge/Design-Combinational_Logic-yellow)
![Architecture](https://img.shields.io/badge/Architecture-Hierarchical-lightgrey)

## Overview

This project implements an eight-bit binary-to-BCD converter using the double dabble algorithm, also known as the shift-add-3 algorithm, on the Xilinx Artix-7 FPGA.

The converter transforms an unsigned eight-bit binary value into a twelve-bit Binary Coded Decimal (BCD) representation containing three individual decimal digits.

The design utilizes seven interconnected conditional add-3 modules and combinational signal routing without requiring clock signals, registers, or sequential state machines.

The second part integrates the converter into the digital calculator developed in Lab 01, extending its arithmetic output from binary representation to BCD representation.

The integrated calculator supports addition, subtraction, multiplication, negative-result indication, carry detection, and signed overflow detection.

Developed as part of ECE 3300 at California State Polytechnic University, Pomona.

---

## Objectives

- Understand Binary Coded Decimal representation.
- Convert eight-bit binary values into three-digit BCD values.
- Implement the double dabble algorithm.
- Develop a conditional add-3 correction module.
- Utilize behavioral and structural Verilog modeling.
- Implement combinational shifting through signal connections.
- Develop hierarchical conversion architectures.
- Understand simulation-based functional verification.
- Integrate the converter into an existing arithmetic calculator.
- Implement negative-result and magnitude processing.
- Interface arithmetic results with FPGA output LEDs.
- Reuse previously developed Verilog modules.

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
- Onboard slide switches
- Onboard LEDs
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
| Algorithm | Double dabble |
| Logic type | Combinational |
| Binary converter input | 8 bits |
| BCD converter output | 12 bits |
| Decimal output range | 000-255 |
| Number of BCD digits | 3 |
| Add-3 module instances | 7 |
| Calculator operand width | 4 bits |
| Calculator operations | Addition, subtraction, multiplication |
| Operation select width | 2 bits |
| Clock requirement | None |
| Reset requirement | None |

---

# Part 1 | Binary-to-BCD Converter

## Binary Coded Decimal

Binary Coded Decimal represents each individual decimal digit using a separate four-bit binary value.

Unlike conventional binary representation, each BCD group represents a decimal digit from zero through nine.

### BCD Representation Table

| Decimal Digit | BCD Representation |
|---|---|
| 0 | 0000 |
| 1 | 0001 |
| 2 | 0010 |
| 3 | 0011 |
| 4 | 0100 |
| 5 | 0101 |
| 6 | 0110 |
| 7 | 0111 |
| 8 | 1000 |
| 9 | 1001 |

The remaining six four-bit combinations are not valid individual BCD digits.

### Binary and BCD Comparison

| Decimal Value | Conventional Binary | BCD |
|---|---|---|
| 9 | 00001001 | 0000 0000 1001 |
| 12 | 00001100 | 0000 0001 0010 |
| 25 | 00011001 | 0000 0010 0101 |
| 99 | 01100011 | 0000 1001 1001 |
| 100 | 01100100 | 0001 0000 0000 |
| 255 | 11111111 | 0010 0101 0101 |

BCD representation is particularly useful when preparing numerical values for decimal displays, seven-segment displays, and LCD interfaces.

---

## Double Dabble Algorithm

The double dabble algorithm converts conventional binary numbers into BCD through repeated conditional addition and bit shifting.

The algorithm follows these general steps:

1. Initialize the BCD digits to zero.
2. Examine each intermediate BCD digit.
3. If a digit is greater than or equal to five, add three.
4. Shift the combined representation one position to the left.
5. Introduce the next binary input bit.
6. Repeat until every binary input bit has been processed.

For an eight-bit input, the algorithm processes eight binary digits.

The retained implementation realizes these operations through combinational hardware rather than clocked sequential processing.

### Algorithm Flowchart

```mermaid
flowchart TD
    A["8-bit Binary Input"] --> B["Initialize BCD Digits"]
    B --> C["Examine Intermediate Digits"]
    C --> D{"Digit >= 5?"}
    D -->|Yes| E["Add 3"]
    D -->|No| F["Keep Original Value"]
    E --> G["Shift Left"]
    F --> G
    G --> H{"All Input Bits Processed?"}
    H -->|No| C
    H -->|Yes| I["12-bit BCD Output"]
```

This flowchart describes the conceptual algorithm. The actual Verilog implementation uses a fixed combinational network rather than a sequential loop or finite state machine.

---

## Shift-Add-3 Principle

A left shift multiplies a binary number by two.

However, conventional binary arithmetic must be corrected when representing decimal digits.

If an intermediate BCD digit is greater than or equal to five, adding three before the shift produces the appropriate decimal correction.

### Example

Consider the intermediate value six:

```text
Original value:    0110
Add three:         0011
                   ----
Corrected value:   1001

Shift left:        0001 0010
Decimal result:       1    2
```

The resulting BCD representation is 12.

---

# Conditional Add-3 Module

## Module Overview

The add_3 module implements the correction operation required by the double dabble algorithm.

It accepts a four-bit input and produces a four-bit corrected output.

Inputs ranging from zero through four pass through unchanged.

Inputs ranging from five through nine are increased by three.

Inputs from ten through fifteen are treated as don't-care conditions.

## Port Configuration

| Signal | Direction | Width | Description |
|---|---|---|---|
| A | Input | 4 bits | Intermediate BCD digit |
| S | Output | 4 bits | Corrected digit |

## Add-3 Truth Table

| Decimal Input | A[3:0] | S[3:0] | Operation |
|---|---|---|---|
| 0 | 0000 | 0000 | Pass through |
| 1 | 0001 | 0001 | Pass through |
| 2 | 0010 | 0010 | Pass through |
| 3 | 0011 | 0011 | Pass through |
| 4 | 0100 | 0100 | Pass through |
| 5 | 0101 | 1000 | Add 3 |
| 6 | 0110 | 1001 | Add 3 |
| 7 | 0111 | 1010 | Add 3 |
| 8 | 1000 | 1011 | Add 3 |
| 9 | 1001 | 1100 | Add 3 |
| 10 | 1010 | XXXX | Don't care |
| 11 | 1011 | XXXX | Don't care |
| 12 | 1100 | XXXX | Don't care |
| 13 | 1101 | XXXX | Don't care |
| 14 | 1110 | XXXX | Don't care |
| 15 | 1111 | XXXX | Don't care |

## Original Verilog Implementation

```verilog
module add_3(
    input [3:0] A,
    output reg [3:0] S
);

always @(*) begin
    case(A)
        4'b0000: S = 4'b0000;
        4'b0001: S = 4'b0001;
        4'b0010: S = 4'b0010;
        4'b0011: S = 4'b0011;
        4'b0100: S = 4'b0100;

        4'b0101: S = 4'b1000;
        4'b0110: S = 4'b1001;
        4'b0111: S = 4'b1010;
        4'b1000: S = 4'b1011;
        4'b1001: S = 4'b1100;

        default: S = 4'bxxxx;
    endcase
end

endmodule
```

The original implementation uses behavioral Verilog modeling with a combinational always block and an explicit case statement.

Every input condition is assigned an output value, including the default condition.

Although the output is declared using the Verilog reg data type, the module describes combinational logic and does not require a physical storage register.

The don't-care outputs are intended for input combinations that do not occur during valid intermediate BCD processing.

---

## Add-3 Functional Architecture

```mermaid
flowchart LR
    A["A[3:0]"] --> B{"Input Range"}
    B -->|"0-4"| C["Unchanged Value"]
    B -->|"5-9"| D["Add Three"]
    B -->|"10-15"| E["Don't Care"]
    C --> S["S[3:0]"]
    D --> S
    E --> S
```

The diagram represents the functional behavior of the original case-based implementation.

---

# Eight-Bit Binary-to-BCD Converter

## Module Overview

The bin2bcd module implements a combinational eight-bit binary-to-BCD conversion network using seven instances of the add_3 module.

The intermediate correction results are connected through four-bit internal wires.

Bit shifting is achieved through concatenation and direct signal connections.

## Port Configuration

| Signal | Direction | Width | Description |
|---|---|---|---|
| bin | Input | 8 bits | Unsigned binary input |
| bcd | Output | 12 bits | Three-digit BCD representation |

## Input and Output Ranges

The eight-bit unsigned input range is:

$$
0 \leq bin \leq 255
$$

The output contains three independent four-bit decimal digits.

| Output Bits | Decimal Digit |
|---|---|
| bcd[11:8] | Hundreds |
| bcd[7:4] | Tens |
| bcd[3:0] | Ones |

---

## Internal Signal Organization

The original implementation declares seven four-bit intermediate signals.

```verilog
wire [3:0] s1;
wire [3:0] s2;
wire [3:0] s3;
wire [3:0] s4;
wire [3:0] s5;
wire [3:0] s6;
wire [3:0] s7;
```

Each internal signal receives the output of one conditional add-3 module.

| Signal | Source Module Instance |
|---|---|
| s1 | add1 |
| s2 | add2 |
| s3 | add3 |
| s4 | add4 |
| s5 | add5 |
| s6 | add6 |
| s7 | add7 |

---

## Structural Verilog Implementation

### Initial Correction Stage

```verilog
add_3 add1 (
    .A({1'b0, bin[7], bin[6], bin[5]}),
    .S(s1)
);
```

The first correction module processes the three most significant binary input bits, extended with a leading zero.

### Intermediate Correction Stages

```verilog
add_3 add2 (
    .A({s1[2], s1[1], s1[0], bin[4]}),
    .S(s2)
);

add_3 add3 (
    .A({s2[2], s2[1], s2[0], bin[3]}),
    .S(s3)
);
```

These stages introduce additional binary input bits while propagating intermediate correction results.

### Higher-Order Digit Processing

```verilog
add_3 add4 (
    .A({1'b0, s1[3], s2[3], s3[3]}),
    .S(s4)
);
```

The fourth correction module combines the higher-order bits produced by the earlier correction stages.

### Remaining Correction Stages

```verilog
add_3 add5 (
    .A({s3[2], s3[1], s3[0], bin[2]}),
    .S(s5)
);

add_3 add6 (
    .A({s4[2], s4[1], s4[0], s5[3]}),
    .S(s6)
);

add_3 add7 (
    .A({s5[2], s5[1], s5[0], bin[1]}),
    .S(s7)
);
```

The remaining stages complete the combinational correction network and generate the intermediate values required for the final BCD digits.

---

## Complete Correction Network

```mermaid
flowchart TD
    B["bin[7:5]"] --> A1["Add-3: add1"]
    A1 -->|"s1[2:0]"| A2["Add-3: add2"]
    B4["bin[4]"] --> A2

    A2 -->|"s2[2:0]"| A3["Add-3: add3"]
    B3["bin[3]"] --> A3

    A1 -->|"s1[3]"| A4["Add-3: add4"]
    A2 -->|"s2[3]"| A4
    A3 -->|"s3[3]"| A4

    A3 -->|"s3[2:0]"| A5["Add-3: add5"]
    B2["bin[2]"] --> A5

    A4 -->|"s4[2:0]"| A6["Add-3: add6"]
    A5 -->|"s5[3]"| A6

    A5 -->|"s5[2:0]"| A7["Add-3: add7"]
    B1["bin[1]"] --> A7

    A4 -->|"s4[3]"| O["12-bit BCD Output"]
    A6 -->|"s6[3:0]"| O
    A7 -->|"s7[3:0]"| O

    B0["bin[0]"] --> O
    Z["Constant Zero Bits"] --> O
```

The converter contains seven correction modules connected entirely through combinational signal paths.

No clocked shift registers or sequential processing elements are required.

---

## Final BCD Output Assignments

The original implementation assembles the twelve-bit BCD result using the intermediate correction outputs.

```verilog
assign bcd[11] = 1'b0;
assign bcd[10] = 1'b0;

assign bcd[9] = s4[3];

assign bcd[8] = s6[3];
assign bcd[7] = s6[2];
assign bcd[6] = s6[1];
assign bcd[5] = s6[0];

assign bcd[4] = s7[3];
assign bcd[3] = s7[2];
assign bcd[2] = s7[1];
assign bcd[1] = s7[0];

assign bcd[0] = bin[0];
```

### Output Signal Mapping

| BCD Output | Signal Source |
|---|---|
| bcd[11] | Constant 0 |
| bcd[10] | Constant 0 |
| bcd[9] | s4[3] |
| bcd[8] | s6[3] |
| bcd[7] | s6[2] |
| bcd[6] | s6[1] |
| bcd[5] | s6[0] |
| bcd[4] | s7[3] |
| bcd[3] | s7[2] |
| bcd[2] | s7[1] |
| bcd[1] | s7[0] |
| bcd[0] | bin[0] |

The two most significant BCD bits remain zero because the maximum eight-bit unsigned value is 255.

The hundreds digit can therefore only represent zero, one, or two.

The least significant binary input bit connects directly to the least significant BCD output bit.

---

## Example Conversion: Binary 255

The maximum eight-bit unsigned binary value is:

```text
11111111
```

The conceptual double dabble process produces the following intermediate decimal values after each input bit is processed.

| Processed Bits | Intermediate Decimal | Hundreds | Tens | Ones |
|---|---|---|---|---|
| 1 | 1 | 0000 | 0000 | 0001 |
| 11 | 3 | 0000 | 0000 | 0011 |
| 111 | 7 | 0000 | 0000 | 0111 |
| 1111 | 15 | 0000 | 0001 | 0101 |
| 11111 | 31 | 0000 | 0011 | 0001 |
| 111111 | 63 | 0000 | 0110 | 0011 |
| 1111111 | 127 | 0001 | 0010 | 0111 |
| 11111111 | 255 | 0010 | 0101 | 0101 |

The final result is:

```text
Binary Input: 11111111

BCD Output:

Hundreds    Tens       Ones
  0010      0101       0101

    2         5          5
```

---

# Part 1 | Functional Verification

## Verification Methodology

The laboratory requires verification of the binary-to-BCD converter using a dedicated Verilog testbench.

The intended testbench applies different eight-bit binary values and observes the corresponding twelve-bit BCD outputs.

Recommended verification cases include:

- Zero
- Single-digit decimal values
- Transitions from single-digit to two-digit values
- Transitions from two-digit to three-digit values
- Maximum unsigned input value
- Representative intermediate values

## Expected Conversion Results

| Decimal Input | Binary Input | Expected BCD Output |
|---|---|---|
| 0 | 00000000 | 0000 0000 0000 |
| 1 | 00000001 | 0000 0000 0001 |
| 4 | 00000100 | 0000 0000 0100 |
| 5 | 00000101 | 0000 0000 0101 |
| 9 | 00001001 | 0000 0000 1001 |
| 10 | 00001010 | 0000 0001 0000 |
| 15 | 00001111 | 0000 0001 0101 |
| 25 | 00011001 | 0000 0010 0101 |
| 45 | 00101101 | 0000 0100 0101 |
| 99 | 01100011 | 0000 1001 1001 |
| 100 | 01100100 | 0001 0000 0000 |
| 127 | 01111111 | 0001 0010 0111 |
| 128 | 10000000 | 0001 0010 1000 |
| 150 | 10010110 | 0001 0101 0000 |
| 156 | 10011100 | 0001 0101 0110 |
| 200 | 11001000 | 0010 0000 0000 |
| 225 | 11100001 | 0010 0010 0101 |
| 255 | 11111111 | 0010 0101 0101 |

These values represent mathematically expected conversion results.

## Exhaustive Logical Verification

For portfolio documentation, the retained seven-module correction network was modeled using its original bit connections and add-3 truth table.

The modeled output was compared against the expected packed BCD representation for every possible eight-bit unsigned input.

| Verification Parameter | Result |
|---|---|
| Input range | 0-255 |
| Input combinations evaluated | 256 |
| Matching modeled outputs | 256 |
| Mismatches | 0 |
| Verification method | Independent arithmetic model |

This confirms the logical behavior of the modeled correction network across its full unsigned input range.

This check is separate from a Verilog HDL simulation and does not replace Vivado synthesis or hardware verification.

The original bin2bcd testbench and simulation waveform are not included in the retained source archive.

---

# Part 2 | Digital Calculator with BCD Outputs

## Overview

The second part integrates the binary-to-BCD converter with the arithmetic calculator introduced in Lab 01.

The original calculator contains an adder/subtractor, a carry-save array multiplier, and an eight-bit multiplexer.

The updated calculator extends the arithmetic datapath with negative-result detection, magnitude processing, and a binary-to-BCD converter.

The final result is represented using three groups of four LEDs corresponding to the hundreds, tens, and ones decimal digits.

---

## Calculator Port Configuration

| Signal | Direction | Width | Description |
|---|---|---|---|
| x | Input | 4 bits | First operand |
| y | Input | 4 bits | Second operand |
| op_sel | Input | 2 bits | Arithmetic operation selection |
| result | Output | 12 bits | BCD arithmetic result |
| negative | Output | 1 bit | Negative subtraction indicator |
| carry_out | Output | 1 bit | Adder carry or no-borrow indicator |
| overflow | Output | 1 bit | Signed arithmetic overflow |

## Arithmetic Operation Selection

| op_sel[1] | op_sel[0] | Operation |
|---|---|---|
| 0 | 0 | Addition |
| 0 | 1 | Subtraction |
| 1 | 0 | Multiplication |
| 1 | 1 | Multiplication |

The least significant selection bit controls the adder/subtractor.

The most significant selection bit controls the eight-bit arithmetic result multiplexer.

---

## Calculator Black-Box Architecture

```mermaid
flowchart LR
    X["x[3:0]"] --> C["simple_calc"]
    Y["y[3:0]"] --> C
    S["op_sel[1:0]"] --> C

    C --> R["result[11:0]"]
    C --> N["negative"]
    C --> CO["carry_out"]
    C --> O["overflow"]
```

The diagram represents the calculator's external interface, as required by the second part of the laboratory instructions.

---

## Internal Calculator Architecture

```mermaid
flowchart TD
    X["Operand X"] --> A["Adder/Subtractor"]
    Y["Operand Y"] --> A

    X --> M["CSA Multiplier"]
    Y --> M

    S0["op_sel[0]"] --> A

    A -->|"sum[3:0]"| Z["Zero Extension"]
    A --> C["Carry Out"]
    A --> O["Overflow"]

    Z -->|"sum_extended"| MUX["8-bit MUX"]
    M -->|"product[7:0]"| MUX

    S1["op_sel[1]"] --> MUX

    A --> N["Negative Detection"]
    SEL["Operation Select"] --> N

    N --> NEG["Negative Indicator"]
    N --> MAG["Magnitude Selection"]

    A -->|"sum[3:0]"| MAG
    MUX -->|"binary_result"| MAG

    MAG -->|"magnitude[7:0]"| BCD["Binary-to-BCD Converter"]
    BCD --> R["BCD result[11:0]"]
```

---

## Internal Signal Configuration

The retained simple_calc implementation utilizes the following internal signals.

```verilog
wire [3:0] sum;
wire [7:0] product;
wire [7:0] sum_extended;

wire [7:0] binary_result;
wire [7:0] magnitude;
```

| Signal | Width | Function |
|---|---|---|
| sum | 4 bits | Addition or subtraction result |
| product | 8 bits | Multiplication result |
| sum_extended | 8 bits | Zero-extended arithmetic sum |
| binary_result | 8 bits | Selected binary arithmetic result |
| magnitude | 8 bits | Input to the BCD converter |

---

## Adder/Subtractor Integration

```verilog
adder_subtractor adder_sub (
    .x(x),
    .y(y),
    .add_n(op_sel[0]),
    .s(sum),
    .c_out(carry_out),
    .overflow(overflow)
);
```

The adder/subtractor performs addition or subtraction according to the least significant operation selection bit.

The arithmetic result is four bits wide.

Carry and signed overflow indicators are provided through separate output signals.

## Carry-Save Multiplier Integration

```verilog
csa_multiplier multiplier (
    .m(x),
    .q(y),
    .p(product)
);
```

The multiplier generates an eight-bit unsigned product from the two four-bit operands.

The maximum possible multiplication result is:

$$
15 \times 15 = 225
$$

The three-digit BCD converter can represent this result without exceeding its input range.

---

## Arithmetic Result Selection

The four-bit adder output is extended to eight bits.

```verilog
assign sum_extended = {4'b0000, sum};
```

The extended result and multiplication result are connected to the eight-bit multiplexer.

```verilog
mux_2x1_8bit mux (
    .a(sum_extended),
    .b(product),
    .sel(op_sel[1]),
    .y(binary_result)
);
```

Both arithmetic components operate concurrently.

The multiplexer determines which result is forwarded to the magnitude-processing circuit.

---

# Signed Result and Magnitude Processing

## Negative-Result Detection

The retained calculator includes a negative indicator for subtraction operations.

```verilog
assign negative = (op_sel == 2'b01) && sum[3];
```

The negative indicator is asserted when subtraction is selected and the most significant bit of the four-bit subtraction result is one.

The indicator is not asserted during addition or multiplication.

## Magnitude Conversion

The binary-to-BCD converter accepts an unsigned input.

A negative two's-complement result must therefore be converted into a positive magnitude before BCD conversion.

The original implementation uses the following expression:

```verilog
assign magnitude = negative
    ? {4'b0000, (~sum + 1'b1)}
    : binary_result;
```

When the negative indicator is asserted, the four-bit result is negated using two's-complement arithmetic.

Otherwise, the selected binary result is passed directly to the converter.

### Example: 3 - 5

```text
First operand:       0011
Second operand:      0101

Subtraction result:  1110

Negative indicator:  1

Magnitude calculation:

Invert 1110:         0001
Add one:             0001
                     ----
Magnitude:           0010
```

The magnitude is two.

The expected BCD output is:

```text
0000 0000 0010
```

The separate negative indicator represents the negative sign.

---

## Arithmetic Range Considerations

The calculator retains the four-bit arithmetic result width from the original adder/subtractor architecture.

A four-bit unsigned value ranges from zero through fifteen.

A four-bit signed two's-complement value ranges from negative eight through positive seven.

The negative indicator uses the sign bit of the truncated four-bit subtraction result.

Consequently, it should not be interpreted as a general unsigned comparison between all possible four-bit operands.

Addition results exceeding fifteen are truncated to four bits, with the carry output providing separate carry information.

The carry and overflow outputs remain associated with the adder/subtractor even when multiplication is selected.

These characteristics are retained from the original implementation without modifying the academic source code.

---

# Binary-to-BCD Calculator Integration

The final magnitude is connected to the binary-to-BCD converter.

```verilog
bin2bcd converter (
    .bin(magnitude),
    .bcd(result)
);
```

The converter transforms the selected unsigned magnitude into three individual BCD digits.

## Result Organization

| Result Bits | Decimal Digit |
|---|---|
| result[11:8] | Hundreds |
| result[7:4] | Tens |
| result[3:0] | Ones |

### Example: 12 x 13

```text
X = 12
Y = 13

Operation = Multiplication

Binary Product = 10011100

Decimal Product = 156

BCD Output = 0001 0101 0110
```

The final output represents the decimal digits one, five, and six.

---

# FPGA Hardware Implementation

## Board Configuration

The laboratory specifies the following hardware assignments for the final BCD calculator.

| Board Component | Verilog Signal | Function |
|---|---|---|
| SW0-SW3 | x[3:0] | First operand |
| SW4-SW7 | y[3:0] | Second operand |
| SW14 | op_sel[0] | Addition/subtraction selection |
| SW15 | op_sel[1] | Multiplication selection |
| LED0-LED3 | result[3:0] | Ones digit |
| LED4-LED7 | result[7:4] | Tens digit |
| LED8-LED11 | result[11:8] | Hundreds digit |
| LED13 | negative | Negative-result indicator |
| LED14 | carry_out | Carry or no-borrow indicator |
| LED15 | overflow | Signed overflow indicator |

LED12 is not assigned by the original laboratory specifications.

## Physical Interface Architecture

```mermaid
flowchart LR
    X["SW0-SW3"] --> C["BCD Calculator"]
    Y["SW4-SW7"] --> C
    S["SW14-SW15"] --> C

    C --> H["LED8-LED11: Hundreds"]
    C --> T["LED4-LED7: Tens"]
    C --> O["LED0-LED3: Ones"]

    C --> N["LED13: Negative"]
    C --> CO["LED14: Carry"]
    C --> OV["LED15: Overflow"]
```

## Operation Selection Switches

| SW15 | SW14 | Selected Operation |
|---|---|---|
| LOW | LOW | Addition |
| LOW | HIGH | Subtraction |
| HIGH | LOW | Multiplication |
| HIGH | HIGH | Multiplication |

The switches provide binary arithmetic operands, while the output LEDs display the individual BCD digit encodings.

---

# Expected Hardware Results

## Addition

| X | Y | Mathematical Result | Expected BCD Magnitude |
|---|---|---|---|
| 2 | 3 | 5 | 0000 0000 0101 |
| 4 | 5 | 9 | 0000 0000 1001 |
| 5 | 5 | 10 | 0000 0001 0000 |
| 7 | 8 | 15 | 0000 0001 0101 |

## Subtraction

| X | Y | Mathematical Result | Expected BCD Magnitude | Negative |
|---|---|---|---|---|
| 7 | 3 | 4 | 0000 0000 0100 | 0 |
| 5 | 5 | 0 | 0000 0000 0000 | 0 |
| 3 | 5 | -2 | 0000 0000 0010 | 1 |
| 2 | 7 | -5 | 0000 0000 0101 | 1 |

## Multiplication

| X | Y | Product | Expected BCD Output |
|---|---|---|---|
| 0 | 10 | 0 | 0000 0000 0000 |
| 5 | 5 | 25 | 0000 0010 0101 |
| 9 | 5 | 45 | 0000 0100 0101 |
| 12 | 13 | 156 | 0001 0101 0110 |
| 15 | 10 | 150 | 0001 0101 0000 |
| 15 | 15 | 225 | 0010 0010 0101 |

These tables describe expected behavior assuming the original supporting arithmetic modules operate as specified.

They do not represent newly recorded physical FPGA measurements.

---

## Example Hardware Demonstration

### Operation: 5 x 5

Configure the operand switches as follows:

```text
X = 0101
Y = 0101
```

| Board Switch | State |
|---|---|
| SW0 | HIGH |
| SW1 | LOW |
| SW2 | HIGH |
| SW3 | LOW |
| SW4 | HIGH |
| SW5 | LOW |
| SW6 | HIGH |
| SW7 | LOW |
| SW14 | LOW |
| SW15 | HIGH |

The expected decimal result is 25.

```text
Hundreds     Tens      Ones
  0000       0010      0101
```

The expected active BCD result LEDs are:

- LED0
- LED2
- LED5

All other BCD result LEDs remain off.

LED13 remains off because the selected operation is multiplication.

LED14 and LED15 originate from the concurrently operating adder/subtractor and should not be interpreted as multiplication status indicators.

---

# Hierarchical Module Organization

```mermaid
flowchart TD
    A["simple_calc"] --> B["adder_subtractor"]
    A --> C["csa_multiplier"]
    A --> D["mux_2x1_8bit"]
    A --> E["bin2bcd"]
    A --> F["Sign and Magnitude Logic"]

    E --> G["add_3 x 7"]

    B --> H["Supporting Adder Modules"]
    C --> I["Partial-Product Generators"]
    C --> J["Full Adders"]
```

## Module Summary

| Module | Function |
|---|---|
| add_3 | Conditional BCD correction |
| bin2bcd | Eight-bit binary-to-BCD conversion |
| simple_calc | Integrated arithmetic calculator |
| adder_subtractor | Addition and subtraction |
| csa_multiplier | Unsigned multiplication |
| mux_2x1_8bit | Arithmetic result selection |

The project demonstrates the reuse of previously developed arithmetic circuits in a more advanced digital datapath.

---

# Repository Structure

```text
02-Binary-to-BCD-Converter/
|
|-- README.md
|-- add_3.v
|-- bin2bcd.v
`-- simple_calc.v
```

## Source Code

| File | Description |
|---|---|
| [add_3.v](./add_3.v) | Four-bit conditional add-3 correction circuit |
| [bin2bcd.v](./bin2bcd.v) | Structural eight-bit binary-to-BCD converter |
| [simple_calc.v](./simple_calc.v) | Integrated calculator with BCD output |

All available original Verilog implementations have been preserved without functional modifications.

Source filenames are standardized with Verilog file extensions for repository organization.

The retained source files represent the conversion circuit and final integrated calculator implementation.

Earlier exercises and verification requirements are documented for architectural context.

## Supporting Dependencies

The integrated calculator reuses arithmetic modules introduced in Lab 01.

| Dependency | Function | Location |
|---|---|---|
| csa_multiplier | Carry-save multiplication | Lab 01 |
| mq_4bit | Partial-product generation | Lab 01 |
| mux_2x1_8bit | Arithmetic result selection | Lab 01 |
| adder_subtractor | Combined addition/subtraction | Course starter code |
| rca_nbit | Ripple-carry addition | Course starter code |
| full_adder | Arithmetic building block | Course starter code |
| half_adder | Fundamental addition circuit | Course starter code |

The retained Lab 01 implementations are available in the preceding portfolio directory.

[View Lab 01 Source Files](../01-Carry-Save-Multiplier-and-Calculator/)

The original instructor-provided arithmetic dependencies must be supplied separately where they are not included in the retained source files.

---

# Build and Run

## Part 1: Binary-to-BCD Converter

1. Open Xilinx Vivado.
2. Create a new RTL project.
3. Select the Artix-7 device xc7a100tcsg324-1.
4. Add add_3.v as a design source.
5. Add bin2bcd.v as a design source.
6. Set bin2bcd as the design top module.
7. Add a compatible binary-to-BCD testbench as a simulation source.
8. Run Behavioral Simulation.
9. Apply representative binary input values.
10. Compare the output against the expected BCD representations.

The standalone converter requires only the two included conversion modules as design dependencies.

A simulation testbench must be supplied separately for Vivado behavioral testing.

## Part 2: Integrated Calculator

1. Add add_3.v, bin2bcd.v, and simple_calc.v.
2. Import the required arithmetic modules from Lab 01.
3. Add the original instructor-provided arithmetic dependencies.
4. Set simple_calc as the top-level design module.
5. Configure the XDC constraints according to the documented board assignments.
6. Run synthesis.
7. Run implementation.
8. Generate the bitstream.
9. Connect the Nexys A7-100T development board.
10. Open Vivado Hardware Manager.
11. Program the FPGA.
12. Configure the arithmetic operands using SW0-SW7.
13. Select the operation using SW14 and SW15.
14. Observe the three BCD digit groups.
15. Observe the negative, carry, and overflow indicators.

The original project-specific XDC configuration is not included in the retained Lab 02 archive.

The integrated calculator requires its original supporting dependencies and compatible physical pin constraints before a complete FPGA build can be reproduced.

---

# Functional Validation

The original laboratory assignment received full academic credit.

Static source review covers:

- Conditional add-3 correction logic
- Behavioral case-based modeling
- Seven add-3 module instances
- Intermediate bit routing
- Combinational shifting
- Twelve-bit BCD output assembly
- Arithmetic module integration
- Operation selection
- Negative-result detection
- Two's-complement magnitude processing
- Carry and signed overflow outputs

The converter's correction network was additionally evaluated using an independent arithmetic model of all 256 possible eight-bit unsigned inputs.

All modeled conversion outputs matched their expected packed BCD representations.

The documented calculator results are calculated functional expectations.

No new Vivado HDL simulation, synthesis report, timing analysis, or physical FPGA verification has been performed for this portfolio.

---

# Engineering Skills Demonstrated

## Digital Logic Design

- Binary number systems
- Binary Coded Decimal representation
- Combinational logic
- Conditional arithmetic correction
- Double dabble algorithm
- Multi-bit signal routing
- Binary shifting
- Arithmetic datapath design

## Verilog HDL

- Behavioral modeling
- Structural modeling
- Case statements
- Combinational always blocks
- Hierarchical module instantiation
- Named port connections
- Multi-bit buses
- Concatenation
- Conditional operators
- Bit selection
- Continuous assignments

## Digital Arithmetic

- Binary multiplication
- Two's-complement subtraction
- Magnitude conversion
- Signed result interpretation
- Carry detection
- Overflow detection
- Decimal result representation

## FPGA Development

- RTL project configuration
- Modular hardware integration
- FPGA synthesis workflow
- Physical pin configuration
- Bitstream generation
- LED-based output representation
- Hardware verification methodology

## Engineering Practices

- Reusable hardware components
- Hierarchical architecture
- Functional verification
- Arithmetic boundary analysis
- Modular system integration
- Technical documentation

---

# Relationship to Previous Laboratories

```mermaid
flowchart LR
    A["Lab 00: Multiplexers"] --> B["Lab 01: Arithmetic Calculator"]
    B --> C["Lab 02: Binary-to-BCD"]
    C --> D["Decimal Output Representation"]
```

Lab 00 introduced hierarchical multiplexer design and reusable Verilog modules.

Lab 01 introduced digital arithmetic through addition, subtraction, multiplication, and arithmetic result selection.

Lab 02 extends these concepts through decimal conversion and integrated numerical output processing.

The converter developed in this laboratory establishes a foundation for subsequent seven-segment display systems.

---

## Applications

Binary-to-BCD conversion is relevant to:

- Digital calculators
- Seven-segment display systems
- Digital clocks
- Stopwatches and timers
- Frequency counters
- Digital measuring instruments
- FPGA-based numerical displays
- Embedded digital systems
- Arithmetic logic units
- Human-readable numerical interfaces

---

## Academic Context

| Category | Information |
|---|---|
| University | Cal Poly Pomona |
| Course | ECE 3300 |
| Laboratory | Lab 02 |
| Topic | Binary-to-BCD |
| Algorithm | Double Dabble |
| Platform | Artix-7 FPGA |
| Academic Result | Full Credit |

## Acknowledgments

Developed as part of ECE 3300 coursework at California State Polytechnic University, Pomona.

The original laboratory instructions, conversion architecture, and supporting academic materials were provided by the course instructor.

The arithmetic calculator incorporates concepts and modules introduced in previous laboratory assignments.

The hardware platform is provided by Digilent, utilizing Xilinx Artix-7 FPGA technology.

Original academic implementations are retained for engineering portfolio documentation.

---

## Navigation

[Previous Lab: Carry-Save Multiplier and Calculator](../01-Carry-Save-Multiplier-and-Calculator/README.md)

[Return to Artix-7 FPGA Digital Design Portfolio](../README.md)
