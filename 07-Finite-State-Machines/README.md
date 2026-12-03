
# Lab 07 | Finite State Machines and Sequence Detection

![FPGA](https://img.shields.io/badge/FPGA-Artix--7-blue)
![Language](https://img.shields.io/badge/Language-Verilog_HDL-orange)
![IDE](https://img.shields.io/badge/IDE-Vivado_2022.2-red)
![Design](https://img.shields.io/badge/Design-Sequential_Logic-purple)
![Architecture](https://img.shields.io/badge/Architecture-FSM-green)
![Verification](https://img.shields.io/badge/Verification-Behavioral_Simulation-yellow)
![FSM](https://img.shields.io/badge/FSM-Mealy_and_Moore-lightgrey)

## Overview

This project demonstrates the design and implementation of finite state machines using Verilog HDL and Xilinx Vivado 2022.2.

The laboratory introduces state-based sequential logic, binary sequence detection, parity tracking, overlapping sequence recognition, and behavioral simulation.

Three independent finite state machine implementations are developed:

1. A dual sequence detector recognizing the binary sequences 010 and 1001.
2. An even/odd parity detector incorporating consecutive-zero detection.
3. A consecutive sequence detector designed around the detection of three or more identical binary inputs.

The project demonstrates both Mealy and Moore finite state machine architectures, with individual Verilog testbenches provided for each implementation.

Unlike previous laboratories, this assignment focuses exclusively on behavioral simulation and does not require physical FPGA programming.

Developed collaboratively as part of ECE 3300 at California State Polytechnic University, Pomona.

---

## Objectives

- Understand finite state machine architecture.
- Implement synchronous sequential logic.
- Develop state transition diagrams.
- Implement Mealy and Moore state machines.
- Design binary sequence detectors.
- Recognize overlapping input sequences.
- Implement parity tracking.
- Utilize encoded state registers.
- Separate sequential and combinational logic.
- Develop Verilog simulation testbenches.
- Analyze state transitions and output timing.
- Verify sequential circuit behavior using Vivado.

---

## Technologies Used

- Verilog HDL
- Xilinx Vivado 2022.2
- RTL Design
- Behavioral Simulation
- Finite State Machine Modeling
- Digital Waveform Analysis
- Verilog Testbenches
- Xilinx Artix-7 Development Environment

Physical FPGA implementation and XDC constraints are not required for this laboratory.

---

## Technical Specifications

| Parameter | Specification |
|---|---|
| Language | Verilog HDL |
| Development environment | Vivado 2022.2 |
| Design type | Sequential and combinational logic |
| FSM implementations | 3 |
| FSM architectures | Mealy and Moore |
| State encoding | Binary |
| State register width | 3 bits per FSM |
| Clock transition | Rising edge |
| Input width | 1 bit |
| Output width | 1 bit |
| Testbench clock period | 10 ns |
| Simulated clock frequency | 100 MHz |
| Simulation timescale | 1 ns / 1 ps |
| Initialization | Initial state S0 |
| External reset port | Not implemented |
| Physical FPGA programming | Not required |

---

# Finite State Machine Fundamentals

## Overview

A finite state machine is a sequential digital circuit that transitions between a finite number of states according to its current state and external inputs.

Unlike purely combinational circuits, an FSM retains information about previously processed inputs.

This makes finite state machines useful for sequence detection, communication protocols, control systems, and digital processors.

## General FSM Architecture

```mermaid
flowchart LR
    X["Input x"] --> NS["Next-State Logic"]
    Q["State Register"] --> NS
    NS -->|"next_state"| Q

    CLK["Clock"] --> Q

    Q --> OUT["Output Logic"]
    OUT --> Y["Output y"]
```

The state register stores the current state.

The next-state logic determines which state should be entered at the next rising clock edge.

The output logic generates the FSM response.

---

## Mealy State Machine

A Mealy FSM generates its output according to both its current state and current input.

$$
y=f(state,x)
$$

```mermaid
flowchart LR
    X["Input x"] --> NS["Next-State Logic"]
    Q["State Register"] --> NS
    NS --> Q

    CLK["Clock"] --> Q

    X --> OUT["Output Logic"]
    Q --> OUT
    OUT --> Y["Output y"]
```

Because the output depends directly on the input, it can change between rising clock edges.

The dual sequence detector and consecutive sequence detector utilize Mealy-style output logic.

---

## Moore State Machine

A Moore FSM generates its output according to its current state.

$$
y=f(state)
$$

```mermaid
flowchart LR
    X["Input x"] --> NS["Next-State Logic"]
    Q["State Register"] --> NS
    NS --> Q

    CLK["Clock"] --> Q

    Q --> OUT["Output Logic"]
    OUT --> Y["Output y"]
```

The even/odd consecutive-zero detector utilizes Moore output logic.

## Architecture Comparison

| Characteristic | Mealy FSM | Moore FSM |
|---|---|---|
| Output dependency | State and input | State only |
| Direct input-to-output path | Yes | No |
| Output timing | Can change between clock edges | Associated with state transitions |
| Laboratory implementations | Dual and consecutive sequence detectors | Even/odd consecutive-zero detector |

---

# Part 1A | Dual Sequence Detector

## Overview

The dual_sequence_detector module implements a six-state Mealy FSM that detects two binary input sequences:

- 010
- 1001

The design retains information about previously received bits and recognizes valid overlapping patterns.

The implementation follows the concepts presented in the instructional resource supplied with the laboratory assignment.

Reference:

[Dual Sequence Detector Instructional Video](https://youtu.be/oSP5Gl1Z8DI)

---

## Module Interface

```verilog
module dual_sequence_detector(
    input wire clk,
    input wire x,
    output reg y
);
```

| Signal | Direction | Description |
|---|---|---|
| clk | Input | System clock |
| x | Input | Serial binary input |
| y | Output | Sequence detection indicator |

A logic HIGH output indicates a matching sequence according to the current state and input.

---

## State Encoding

```verilog
localparam S0 = 3'd0,
           S1 = 3'd1,
           S2 = 3'd2,
           S3 = 3'd3,
           S4 = 3'd4,
           S5 = 3'd5;
```

The six states are represented using three-bit binary encoding.

The minimum state register width is:

$$
\lceil\log_2(6)\rceil=3
$$

## State Definitions

The following descriptions represent the significant input history retained by each state.

| State | Binary Encoding | Meaning |
|---|---|---|
| S0 | 000 | Initial state |
| S1 | 001 | Relevant suffix 0 |
| S2 | 010 | Relevant suffix 01 |
| S3 | 011 | Relevant suffix 10 |
| S4 | 100 | Relevant suffix 1 |
| S5 | 101 | Relevant suffix 100 |

These suffixes allow the FSM to retain useful information for detecting either target sequence.

---

## State Register

```verilog
reg [2:0] state, next_state;

initial state = S0;

always @(posedge clk)
    state <= next_state;
```

The state register is initialized to S0.

At each rising clock edge, the current state is updated with the computed next state.

The retained implementation does not provide an external reset input.

---

## Next-State and Output Logic

The implementation uses a combined case statement containing both the current state and input.

```verilog
always @(*) begin
    next_state = state;
    y = 1'b0;

    case ({state, x})

        {S0, 1'b0}: next_state = S1;
        {S0, 1'b1}: next_state = S4;

        {S1, 1'b0}: next_state = S1;
        {S1, 1'b1}: next_state = S2;

        {S2, 1'b0}: begin
            next_state = S3;
            y = 1'b1;
        end

        {S2, 1'b1}: next_state = S4;

        {S3, 1'b0}: next_state = S5;
        {S3, 1'b1}: next_state = S2;

        {S4, 1'b0}: next_state = S3;
        {S4, 1'b1}: next_state = S4;

        {S5, 1'b0}: next_state = S1;

        {S5, 1'b1}: begin
            next_state = S2;
            y = 1'b1;
        end

        default: next_state = S0;

    endcase
end
```

The output defaults to zero.

Two specific state-and-input combinations assert the detection output.

---

## State Transition Table

| Current State | x = 0: Next State | y | x = 1: Next State | y |
|---|---|---|---|---|
| S0 | S1 | 0 | S4 | 0 |
| S1 | S1 | 0 | S2 | 0 |
| S2 | S3 | 1 | S4 | 0 |
| S3 | S5 | 0 | S2 | 0 |
| S4 | S3 | 0 | S4 | 0 |
| S5 | S1 | 0 | S2 | 1 |

---

## State Diagram

The transition labels follow the Mealy convention:

**input / output**

```mermaid
stateDiagram-v2
    [*] --> S0

    S0 --> S1: 0/0
    S0 --> S4: 1/0

    S1 --> S1: 0/0
    S1 --> S2: 1/0

    S2 --> S3: 0/1
    S2 --> S4: 1/0

    S3 --> S5: 0/0
    S3 --> S2: 1/0

    S4 --> S3: 0/0
    S4 --> S4: 1/0

    S5 --> S1: 0/0
    S5 --> S2: 1/1
```

The output is asserted on the transitions from S2 to S3 and from S5 to S2.

These transitions represent the detection of 010 and 1001, respectively.

---

## Sequence Detection Example: 010

```text
Initial State: S0

Input:       0     1     0
Next State:  S1    S2    S3
Output:      0     0     1
```

The FSM recognizes the target sequence when a zero follows the previously received sequence 01.

---

## Sequence Detection Example: 1001

```text
Initial State: S0

Input:       1     0     0     1
Next State:  S4    S3    S5    S2
Output:      0     0     0     1
```

After detecting 1001, the FSM transitions to S2 because the suffix 01 can contribute to another valid sequence.

---

## Overlapping Sequence Detection

Consider the input stream:

```text
Input:  0 1 0 1 0
Output: 0 0 1 0 1
```

The detector recognizes two occurrences of 010.

The final zero of the first detected sequence also serves as the first zero of the next occurrence.

Another example is:

```text
Input:  0 1 0 0 1
Output: 0 0 1 0 1
```

This stream contains both target patterns:

- 010 at input positions 1 through 3.
- 1001 at input positions 2 through 5.

The state architecture preserves the necessary suffix information to recognize these overlapping patterns.

The example output values are evaluated for each input bit using the state immediately before its sampling edge.

---

## Expected Functional Tests

Each row assumes an independently initialized FSM unless otherwise stated.

| Input Sequence | Expected Output | Detected Pattern |
|---|---|---|
| 010 | 001 | 010 |
| 1001 | 0001 | 1001 |
| 01010 | 00101 | Two overlapping 010 sequences |
| 01001 | 00101 | 010 and 1001 |
| 0000 | 0000 | None |
| 1111 | 0000 | None |
| 1010 | 0001 | 010 |

These are expected transition-level results, not newly captured simulation measurements.

---

# Part 1A | Behavioral Simulation

## Testbench

The dual_sequence_detector_tb module instantiates the dual sequence detector and applies a series of serial binary inputs.

```verilog
reg clk;
reg x;
wire y;

dual_sequence_detector test (
    .clk(clk),
    .x(x),
    .y(y)
);
```

## Clock Generation

```verilog
initial clk = 0;
always #5 clk = ~clk;
```

The simulated clock changes state every 5 ns.

Therefore:

$$
T_{clk}=10\text{ ns}
$$

$$
f_{clk}=100\text{ MHz}
$$

## Input Stimulus Task

```verilog
task send_bit(input bit_value);
    begin
        @(negedge clk);
        x = bit_value;
        @(posedge clk);
        #1;
    end
endtask
```

The task changes the serial input on the falling clock edge.

The FSM processes its next-state transition on the following rising edge.

A short delay allows the sequential and combinational simulation signals to settle.

For a Mealy FSM, the detection output should also be inspected before the rising edge because the output can change when the state register advances.

---

## Original Test Sequences

The retained testbench applies:

```verilog
// Test sequence 010
send_bit(0);
send_bit(1);
send_bit(0);

// Test sequence 1001
send_bit(1);
send_bit(0);
send_bit(0);
send_bit(1);

// Test overlapping sequences
send_bit(0);
send_bit(1);
send_bit(0);
send_bit(0);
send_bit(1);
```

The testbench provides continuous stimulus rather than independently resetting the FSM between test groups.

An initial zero is also present before the first task invocation.

Consequently, the complete waveform should be interpreted as one continuous input stream.

The original testbench terminates using:

```verilog
#10;
$finish;
```

---

# Part 1B | Even/Odd Consecutive-Zero Detector

## Overview

The even_odd_conseq00 module implements a six-state Moore FSM that tracks two properties of a serial binary input stream:

1. Whether the total number of received ones is even or odd.
2. Whether two consecutive zeros have previously occurred.

The output is asserted when an odd number of ones has been received and a consecutive-zero sequence has been detected.

The consecutive-zero detection condition remains recorded in the FSM after it is established.

Reference:

[Even/Odd Consecutive-Zero FSM Instructional Video](https://youtu.be/doItlPBETEM)

---

## Module Interface

```verilog
module even_odd_conseq00(
    input wire clk,
    input wire x,
    output reg y
);
```

| Signal | Direction | Description |
|---|---|---|
| clk | Input | System clock |
| x | Input | Serial binary input |
| y | Output | Odd-parity and consecutive-zero indicator |

---

## State Encoding

```verilog
localparam S0 = 3'd0,
           S1 = 3'd1,
           S2 = 3'd2,
           S3 = 3'd3,
           S4 = 3'd4,
           S5 = 3'd5;
```

Three bits are used to encode the six states.

## State Definitions

| State | Ones Parity | Consecutive-Zero Status | Output |
|---|---|---|---|
| S0 | Even | No 00 detected; no pending zero | 0 |
| S1 | Odd | No 00 detected; no pending zero | 0 |
| S2 | Even | One consecutive zero received | 0 |
| S3 | Even | 00 previously detected | 0 |
| S4 | Odd | 00 previously detected | 1 |
| S5 | Odd | One consecutive zero received | 0 |

Only state S4 produces an asserted output.

---

## State Register

```verilog
reg [2:0] state, next_state;

initial state = S0;

always @(posedge clk)
    state <= next_state;
```

The initial state represents an even number of ones and no previously detected consecutive-zero sequence.

---

## Next-State Logic

```verilog
always @(*) begin
    next_state = S0;

    case ({state, x})

        {S0, 1'b0}: next_state = S2;
        {S0, 1'b1}: next_state = S1;

        {S1, 1'b0}: next_state = S5;
        {S1, 1'b1}: next_state = S0;

        {S2, 1'b0}: next_state = S3;
        {S2, 1'b1}: next_state = S1;

        {S3, 1'b0}: next_state = S3;
        {S3, 1'b1}: next_state = S4;

        {S4, 1'b0}: next_state = S4;
        {S4, 1'b1}: next_state = S3;

        {S5, 1'b0}: next_state = S4;
        {S5, 1'b1}: next_state = S0;

        default: next_state = S0;

    endcase
end
```

Every received one toggles the tracked parity.

Received zeros do not change the parity.

Two consecutive zeros establish the consecutive-zero detection condition.

---

## Moore Output Logic

```verilog
always @(*) begin
    case (state)
        S4: y = 1'b1;
        default: y = 1'b0;
    endcase
end
```

The output depends only on the current state.

Unlike the Mealy implementation, the input x is not directly referenced in the output logic.

---

## State Transition Table

| Current State | Next State: x = 0 | Next State: x = 1 | Current Output |
|---|---|---|---|
| S0 | S2 | S1 | 0 |
| S1 | S5 | S0 | 0 |
| S2 | S3 | S1 | 0 |
| S3 | S3 | S4 | 0 |
| S4 | S4 | S3 | 1 |
| S5 | S4 | S0 | 0 |

---

## State Diagram

```mermaid
stateDiagram-v2
    [*] --> S0

    state "S0: Even, no 00 / y=0" as S0
    state "S1: Odd, no 00 / y=0" as S1
    state "S2: Even, one zero / y=0" as S2
    state "S3: Even, 00 detected / y=0" as S3
    state "S4: Odd, 00 detected / y=1" as S4
    state "S5: Odd, one zero / y=0" as S5

    S0 --> S2: 0
    S0 --> S1: 1

    S1 --> S5: 0
    S1 --> S0: 1

    S2 --> S3: 0
    S2 --> S1: 1

    S3 --> S3: 0
    S3 --> S4: 1

    S4 --> S4: 0
    S4 --> S3: 1

    S5 --> S4: 0
    S5 --> S0: 1
```

The state labels include the corresponding Moore output value.

Once the FSM reaches S3 or S4, the consecutive-zero condition remains recorded.

Subsequent ones toggle the FSM between even and odd parity states.

---

## Functional Example

Consider the input sequence:

```text
Initial State: S0

Input:       1     0     0     1     1
Next State:  S1    S5    S4    S3    S4
Output:      0     0     1     0     1
```

The first one establishes odd parity.

The following two zeros establish the consecutive-zero condition.

The FSM enters S4 and asserts its output.

The next one changes the parity to even, deasserting the output.

Another one returns the parity to odd and asserts the output again.

---

## Parity Tracking After Detection

After consecutive zeros have been detected:

| Current State | Input | Next State | Output After Transition |
|---|---|---|---|
| S3: Even | 0 | S3 | 0 |
| S3: Even | 1 | S4 | 1 |
| S4: Odd | 0 | S4 | 1 |
| S4: Odd | 1 | S3 | 0 |

Additional zeros preserve the current parity.

Every additional one toggles the parity.

---

## Expected Functional Tests

Each sequence begins from the initial state S0.

| Input Sequence | Output After Each Rising Edge | Explanation |
|---|---|---|
| 1 | 0 | Odd parity, no 00 |
| 10101 | 00000 | Odd parity, no 00 |
| 00 | 00 | Consecutive zeros, even parity |
| 100 | 001 | Odd parity and 00 detected |
| 001 | 001 | 00 detected followed by odd parity |
| 0011 | 0010 | Parity returns to even |
| 1000 | 0011 | Additional zero preserves detection |
| 10011 | 00101 | Parity toggles after detection |

---

# Part 1B | Behavioral Simulation

## Testbench Configuration

The even_odd_conseq00_tb module generates a 10 ns clock period and applies serial binary stimuli.

```verilog
even_odd_conseq00 test (
    .clk(clk),
    .x(x),
    .y(y)
);

initial clk = 0;
always #5 clk = ~clk;
```

The testbench uses the same send_bit task architecture as the dual sequence detector.

Input transitions occur on falling clock edges, and state transitions occur on rising clock edges.

## Original Test Groups

| Test | Applied Bits | Purpose |
|---|---|---|
| 1 | 10101 | Establish odd parity without 00 |
| 2 | 00 | Detect consecutive zeros |
| 3 | 11 | Toggle parity twice |
| 4 | 000 | Verify that additional zeros preserve parity |
| 5 | 1000 | Toggle parity and apply additional zeros |

These test groups are applied continuously without resetting the FSM between groups.

An initial zero is present before the first send_bit invocation.

The full simulation waveform therefore represents continuous sequential state evolution.

---

# Part 2 | Overlapping Consecutive Sequence Detector

## Overview

The conseq_sequence module addresses the laboratory requirement to detect three consecutive identical binary inputs.

The target sequences are:

- 000
- 111

The assignment permits overlapping sequences.

For example, an input stream containing five consecutive zeros contains three overlapping occurrences of 000.

The retained implementation utilizes seven states to track consecutive zeros and consecutive ones.

---

## Module Interface

```verilog
module conseq_sequence(
    input wire clk,
    input wire x,
    output reg y
);
```

| Signal | Direction | Description |
|---|---|---|
| clk | Input | System clock |
| x | Input | Serial binary input |
| y | Output | Consecutive-sequence indicator |

---

## State Encoding

```verilog
localparam S0 = 3'd0,
           S1 = 3'd1,
           S2 = 3'd2,
           S3 = 3'd3,
           S4 = 3'd4,
           S5 = 3'd5,
           S6 = 3'd6;
```

The seven states require a minimum state register width of:

$$
\lceil\log_2(7)\rceil=3
$$

## State Definitions

| State | Binary Encoding | Meaning |
|---|---|---|
| S0 | 000 | Initial state |
| S1 | 001 | One consecutive zero |
| S2 | 010 | Two consecutive zeros |
| S3 | 011 | Three or more sampled zeros |
| S4 | 100 | One consecutive one |
| S5 | 101 | Two consecutive ones |
| S6 | 110 | Three or more sampled ones |

---

## State Register

```verilog
reg [2:0] state, next_state;

initial state = S0;

always @(posedge clk)
    state <= next_state;
```

The current state updates on each rising clock edge.

---

## Original Next-State and Output Logic

```verilog
always @(*) begin
    next_state = S0;
    y = 1'b0;

    case ({state, x})

        // Initial state
        {S0, 1'b0}: next_state = S1;
        {S0, 1'b1}: next_state = S4;

        // One zero
        {S1, 1'b0}: next_state = S2;
        {S1, 1'b1}: next_state = S4;

        // Two zeros
        {S2, 1'b0}: begin
            next_state = S3;
        end
        {S2, 1'b1}: next_state = S4;

        // Three or more zeros
        {S3, 1'b0}: begin
            next_state = S3;
            y = 1'b1;
        end
        {S3, 1'b1}: next_state = S4;

        // One one
        {S4, 1'b0}: next_state = S1;
        {S4, 1'b1}: next_state = S5;

        // Two ones
        {S5, 1'b0}: next_state = S1;
        {S5, 1'b1}: begin
            next_state = S6;
        end

        // Three or more ones
        {S6, 1'b0}: next_state = S1;
        {S6, 1'b1}: begin
            next_state = S6;
            y = 1'b1;
        end

        default: next_state = S0;

    endcase
end
```

The FSM tracks the length of the current run of identical binary values.

When the input changes polarity, the FSM transitions to the first state associated with the new binary value.

---

## State Transition Table

The following table represents the actual retained RTL implementation.

| Current State | x = 0: Next State | y | x = 1: Next State | y |
|---|---|---|---|---|
| S0 | S1 | 0 | S4 | 0 |
| S1 | S2 | 0 | S4 | 0 |
| S2 | S3 | 0 | S4 | 0 |
| S3 | S3 | 1 | S4 | 0 |
| S4 | S1 | 0 | S5 | 0 |
| S5 | S1 | 0 | S6 | 0 |
| S6 | S1 | 0 | S6 | 1 |

---

## State Diagram

```mermaid
stateDiagram-v2
    [*] --> S0

    S0 --> S1: 0/0
    S0 --> S4: 1/0

    S1 --> S2: 0/0
    S1 --> S4: 1/0

    S2 --> S3: 0/0
    S2 --> S4: 1/0

    S3 --> S3: 0/1
    S3 --> S4: 1/0

    S4 --> S1: 0/0
    S4 --> S5: 1/0

    S5 --> S1: 0/0
    S5 --> S6: 1/0

    S6 --> S1: 0/0
    S6 --> S6: 1/1
```

The transition labels represent input/output combinations.

Self-transitions in S3 and S6 permit continued detection while the corresponding input remains unchanged.

---

## Consecutive-Zero Progression

```mermaid
flowchart LR
    S0["S0: Initial"] -->|"0"| S1["S1: One Zero"]
    S1 -->|"0"| S2["S2: Two Zeros"]
    S2 -->|"0"| S3["S3: Three Zeros"]
    S3 -->|"0 / y=1"| S3
```

When the state reaches S3 and the input remains zero, the combinational output becomes asserted.

Changing the input to one deasserts the output and directs the next state to S4.

---

## Consecutive-One Progression

```mermaid
flowchart LR
    S0["S0: Initial"] -->|"1"| S4["S4: One One"]
    S4 -->|"1"| S5["S5: Two Ones"]
    S5 -->|"1"| S6["S6: Three Ones"]
    S6 -->|"1 / y=1"| S6
```

When the state reaches S6 and the input remains one, the combinational output becomes asserted.

Changing the input to zero deasserts the output and directs the next state to S1.

---

## Intended Laboratory Behavior

The laboratory specifies that the output should indicate three or more consecutive identical sampled bits.

| Input Sequence | Intended Detection Sequence |
|---|---|
| 000 | 001 |
| 111 | 001 |
| 0000 | 0011 |
| 11111 | 00111 |
| 010101 | 000000 |
| 000111 | 001001 |
| 111000 | 001001 |

These reference values describe the assignment requirement using output sampling after each input bit has been processed.

---

## Retained Implementation and Output Timing

The retained RTL asserts y only under the following combinations:

```verilog
{S3, 1'b0}
{S6, 1'b1}
```

Therefore, its output depends on both the current state and the current input.

For three consecutive zero samples:

| Sample | State Before Edge | State After Edge | Output Before Edge | Output After Edge, Input Held |
|---|---|---|---|---|
| First zero | S0 | S1 | 0 | 0 |
| Second zero | S1 | S2 | 0 | 0 |
| Third zero | S2 | S3 | 0 | 1 |
| Fourth zero | S3 | S3 | 1 | 1 |

The same behavior applies to consecutive ones using states S4, S5, and S6.

The output becomes asserted after the third rising clock edge if the matching input remains stable.

However, because the output uses Mealy-style combinational logic, changing the input can deassert the detection signal before the next rising clock edge.

A conventional Moore implementation would instead maintain the output according to the detected state alone until the state changes.

This distinction is relevant when interpreting simulation waveforms or connecting the output to other synchronous circuits.

The original academic implementation is preserved without modification.

---

# Part 2 | Behavioral Simulation

## Testbench Configuration

```verilog
module conseq_sequence_tb;

    reg clk;
    reg x;
    wire y;

    conseq_sequence test (
        .clk(clk),
        .x(x),
        .y(y)
    );

    initial clk = 0;
    always #5 clk = ~clk;
```

The testbench instantiates the consecutive sequence detector and generates a 100 MHz simulated clock.

Unlike the Part 1 testbenches, this testbench uses fixed time delays to apply input stimuli.

---

## Original Input Stimulus

```verilog
initial begin
    x = 0;

    // Test 000
    #10 x = 0;
    #10 x = 0;

    // Test overlapping 00000
    #10 x = 0;
    #10 x = 0;

    // Test 111
    #10 x = 1;
    #10 x = 1;
    #10 x = 1;

    // Test overlapping 11111
    #10 x = 1;
    #10 x = 1;

    // Test alternating inputs
    #10 x = 0;
    #10 x = 1;
    #10 x = 0;
    #10 x = 1;

    #10;
    $finish;
end
```

The input is held constant for successive clock periods to establish consecutive runs.

The complete stimulus sequence is:

```text
00000 11111 0101
```

---

## Expected Post-Edge Output

Assuming each output is observed after the rising edge while the corresponding input remains stable:

```text
Input:   00000 11111 0101
Output:  00111 00111 0000
```

The first five samples establish a sequence of consecutive zeros.

The next five samples establish a sequence of consecutive ones.

The final alternating inputs prevent either three-bit sequence from forming.

These values are derived from the retained state transition logic, not from newly captured Vivado simulation results.

---

## Testbench Coverage

| Test | Input | Purpose |
|---|---|---|
| 1 | 000 | Enter the consecutive-zero detection state |
| 2 | 00000 | Verify overlapping zero sequences |
| 3 | 111 | Enter the consecutive-one detection state |
| 4 | 11111 | Verify overlapping one sequences |
| 5 | 0101 | Verify that alternating inputs do not trigger detection |

---

# Verilog Implementation Methodology

## Sequential State Storage

All three FSMs use rising-edge-triggered state registers.

```verilog
always @(posedge clk)
    state <= next_state;
```

The nonblocking assignment models the synchronous update of the state register.

## Combinational Next-State Logic

The next-state logic uses:

```verilog
always @(*)
```

This allows the next state to be recomputed whenever a relevant input or current state changes.

## Combined State and Input Selection

The FSMs use:

```verilog
case ({state, x})
```

The concatenation combines the three-bit state encoding and one-bit serial input into a four-bit case expression.

This allows each state-and-input combination to be described explicitly.

## Default Assignments

The original implementations provide default state or output assignments.

These assignments help define combinational behavior when no specific case condition matches.

Each state machine also includes a default transition to S0 for unspecified state-and-input combinations.

## Initialization

All three implementations contain:

```verilog
initial state = S0;
```

This initializes the simulated FSM state.

The retained modules do not contain external reset ports.

The initialization behavior is appropriate to the provided behavioral simulation workflow. Reset requirements would need separate consideration if these FSMs were incorporated into a larger hardware system.

---

# Simulation Timing

All six files use the simulation timescale:

```verilog
`timescale 1ns / 1ps
```

| Parameter | Value |
|---|---|
| Simulation time unit | 1 ns |
| Simulation time precision | 1 ps |
| Clock half-period | 5 ns |
| Clock period | 10 ns |
| Simulated clock frequency | 100 MHz |
| Input bits per clock | 1 |

## Timing Diagram

The following diagram illustrates the testbench clocking convention.

```text
Clock:    ___/---\___/---\___/---\___
             ^       ^       ^
             |       |       |
          Sample  Sample  Sample

Input:    ----0-------1-------0----

State:    S0   S1      S2      S3
```

Input transitions are positioned away from rising clock edges.

The FSM samples its next-state value at each rising clock edge.

Mealy outputs should be examined in relation to both current-state and input transitions, while Moore outputs are associated with the stored state.

---

# FSM Architecture Comparison

| Characteristic | Dual Sequence Detector | Even/Odd Detector | Consecutive Detector |
|---|---|---|---|
| Module | dual_sequence_detector | even_odd_conseq00 | conseq_sequence |
| Number of states | 6 | 6 | 7 |
| State width | 3 bits | 3 bits | 3 bits |
| FSM type | Mealy | Moore | Mealy |
| Input dependency | Serial binary stream | Serial binary stream | Serial binary stream |
| Primary function | Detect 010 and 1001 | Track parity and 00 | Track identical input runs |
| Output dependency | State and input | State only | State and input |
| Overlapping detection | Supported | Not a sliding-pattern detector | Supported through self-loops |
| External reset | No | No | No |
| Testbench included | Yes | Yes | Yes |
| Physical FPGA implementation | Not required | Not required | Not required |

---

# Project Organization

```mermaid
flowchart TD
    LAB["Lab 07: Finite State Machines"]

    LAB --> P1["Part 1"]
    LAB --> P2["Part 2"]

    P1 --> DUAL["Dual Sequence Detector"]
    P1 --> PAR["Even/Odd Consecutive-Zero Detector"]

    P2 --> CON["Consecutive Sequence Detector"]

    DUAL --> DTB["Dual Sequence Testbench"]
    PAR --> PTB["Even/Odd Testbench"]
    CON --> CTB["Consecutive Sequence Testbench"]

    DTB --> SIM["Vivado Behavioral Simulation"]
    PTB --> SIM
    CTB --> SIM
```

Each FSM is an independent design with its own simulation testbench.

No external RTL module dependencies are required.

---

# Repository Structure

```text
07-Finite-State-Machines/
|
|-- README.md
|
|-- dual_sequence_detector.v
|-- dual_sequence_detector_tb.v
|
|-- even_odd_conseq00.v
|-- even_odd_conseq00_tb.v
|
|-- conseq_sequence.v
`-- conseq_sequence_tb.v
```

---

## Source Code Documentation

### Part 1A: Dual Sequence Detection

| File | Description |
|---|---|
| [dual_sequence_detector.v](./dual_sequence_detector.v) | Six-state Mealy sequence detector |
| [dual_sequence_detector_tb.v](./dual_sequence_detector_tb.v) | Serial input stimulus and overlapping-pattern tests |

### Part 1B: Even/Odd Consecutive-Zero Detection

| File | Description |
|---|---|
| [even_odd_conseq00.v](./even_odd_conseq00.v) | Six-state Moore parity and consecutive-zero detector |
| [even_odd_conseq00_tb.v](./even_odd_conseq00_tb.v) | Parity tracking and consecutive-zero stimulus |

### Part 2: Consecutive Sequence Detection

| File | Description |
|---|---|
| [conseq_sequence.v](./conseq_sequence.v) | Seven-state consecutive-zero and consecutive-one detector |
| [conseq_sequence_tb.v](./conseq_sequence_tb.v) | Consecutive, overlapping, and alternating-input stimulus |

All six original Verilog files are preserved without functional modifications.

---

# Build and Simulate

## Requirements

- Xilinx Vivado 2022.2
- Included Verilog design sources
- Included Verilog simulation testbenches

An FPGA development board is not required to reproduce the behavioral simulations.

---

## Part 1A: Dual Sequence Detector

1. Open Xilinx Vivado.
2. Create a new RTL project.
3. Add dual_sequence_detector.v as a design source.
4. Add dual_sequence_detector_tb.v as a simulation source.
5. Set dual_sequence_detector_tb as the simulation top.
6. Select Run Simulation.
7. Select Run Behavioral Simulation.
8. Add clk, x, y, state, and next_state to the waveform.
9. Run the simulation until completion.
10. Examine the detection behavior for 010 and 1001.
11. Examine overlapping sequence recognition.

---

## Part 1B: Even/Odd Consecutive-Zero Detector

1. Add even_odd_conseq00.v as a design source.
2. Add even_odd_conseq00_tb.v as a simulation source.
3. Set even_odd_conseq00_tb as the simulation top.
4. Run Behavioral Simulation.
5. Observe the state transitions as binary inputs are applied.
6. Verify that the output is asserted only in state S4.
7. Examine parity changes after detecting consecutive zeros.
8. Verify that additional zeros preserve the established detection condition.

---

## Part 2: Consecutive Sequence Detector

1. Add conseq_sequence.v as a design source.
2. Add conseq_sequence_tb.v as a simulation source.
3. Set conseq_sequence_tb as the simulation top.
4. Run Behavioral Simulation.
5. Observe the progression through the consecutive-zero states.
6. Observe the progression through the consecutive-one states.
7. Examine the output during states S3 and S6.
8. Examine the effect of input changes on the combinational output.
9. Verify the alternating-input stimulus.

---

## Recommended Waveform Signals

| Signal | Purpose |
|---|---|
| clk | Identify rising and falling clock edges |
| x | Observe the serial input stream |
| y | Observe sequence detection |
| state | Examine the currently stored FSM state |
| next_state | Examine the computed next state |

The internal state signals are accessible through the instantiated design module in Vivado's simulation scope.

---

# Functional Verification

The original laboratory assignment received full academic credit.

The retained source collection contains all three FSM implementations and their corresponding behavioral simulation testbenches.

## Verification Coverage

| Feature | Applicable Module |
|---|---|
| Detection of 010 | dual_sequence_detector |
| Detection of 1001 | dual_sequence_detector |
| Overlapping binary patterns | dual_sequence_detector |
| Even and odd parity tracking | even_odd_conseq00 |
| Consecutive-zero detection | even_odd_conseq00 |
| Persistent detection history | even_odd_conseq00 |
| Three-zero state progression | conseq_sequence |
| Three-one state progression | conseq_sequence |
| Overlapping identical sequences | conseq_sequence |
| Alternating input rejection | conseq_sequence |
| Rising-edge state transitions | All FSMs |

## Verification Methodology

The original testbenches utilize:

- Clock generation
- Controlled serial input stimulus
- Falling-edge input updates
- Fixed simulation delays
- Continuous state progression
- Overlapping sequence scenarios
- Simulation termination

The retained testbenches are stimulus-based and are intended for waveform inspection.

They do not contain automatic assertions, error counters, or explicit pass/fail comparisons.

The state diagrams, transition tables, and expected output examples documented here are derived from static inspection of the retained source code.

No new Vivado simulation, synthesis, timing analysis, or physical FPGA verification has been performed for this portfolio.

Original waveform screenshots are not included in the retained file collection.

---

# Engineering Skills Demonstrated

## Finite State Machine Design

- Mealy state machine architecture
- Moore state machine architecture
- Binary state encoding
- State transition tables
- State transition diagrams
- State register implementation
- Combinational next-state logic
- State-dependent output logic
- Input-dependent output logic
- State initialization

## Digital Logic Design

- Sequential digital circuits
- Combinational digital circuits
- Binary sequence recognition
- Overlapping pattern detection
- Parity tracking
- Input history retention
- Conditional state transitions
- Synchronous state updates

## Verilog HDL

- Behavioral modeling
- Sequential always blocks
- Combinational always blocks
- Nonblocking assignments
- Blocking assignments
- Local parameters
- Case statements
- Signal concatenation
- Module instantiation
- Default assignments
- Register and wire declarations

## Simulation and Verification

- Verilog testbench development
- Simulation clock generation
- Task-based input stimulus
- Fixed-delay stimulus
- Waveform inspection
- State transition analysis
- Functional test planning
- Output timing analysis
- Continuous input-stream testing
- Expected result calculations

---

# Relationship to Previous Laboratories

```mermaid
flowchart LR
    A["Lab 00: Multiplexers"] --> B["Lab 01: Arithmetic"]
    B --> C["Lab 02: Binary-to-BCD"]
    C --> D["Lab 03: Display Building Blocks"]
    D --> E["Lab 04: Registers"]
    E --> F["Lab 05: Multiplexed Displays"]
    F --> G["Lab 06: Stopwatch"]
    G --> H["Lab 07: Finite State Machines"]
```

Previous laboratories introduced combinational circuits, arithmetic datapaths, numerical conversion, registers, counters, and clock-driven digital systems.

Lab 07 builds upon these concepts by introducing explicit state-based control architectures.

The combination of sequential storage and combinational transition logic establishes a foundation for more complex digital controllers and embedded hardware systems.

---

## Applications

Finite state machines and sequence detection architectures are relevant to:

- Digital communication protocols
- Serial data receivers
- UART controllers
- Processor control units
- Embedded control systems
- Binary pattern recognition
- Parity checking
- Digital signal processing
- Hardware protocol controllers
- Traffic light controllers
- FPGA-based automation
- Digital timing systems

---

## Academic Context

| Category | Information |
|---|---|
| University | Cal Poly Pomona |
| Course | ECE 3300 |
| Laboratory | Lab 07 |
| Topic | Finite State Machines |
| Development environment | Vivado 2022.2 |
| FSM designs | 3 |
| Retained simulation testbenches | 3 |
| Verification approach | Behavioral simulation |
| Academic Result | Full Credit |
| Development | Collaborative laboratory project |

---

## References

The following instructional resources were provided in the original laboratory assignment:

- [Dual Sequence Detector](https://youtu.be/oSP5Gl1Z8DI)
- [Even/Odd Consecutive-Zero Detector](https://youtu.be/doItlPBETEM)

---

## Acknowledgments

Developed collaboratively as part of ECE 3300 coursework at California State Polytechnic University, Pomona.

The laboratory instructions and instructional video resources were provided by the course instructor.

The project demonstrates the application of finite state machine concepts through Verilog RTL implementation and behavioral simulation.

All retained academic source files are preserved for engineering portfolio documentation.

---

## Navigation

[Previous Lab: Digital Stopwatch](../06-Digital-Stopwatch/README.md)

[Return to Artix-7 FPGA Digital Design Portfolio](../README.md)
