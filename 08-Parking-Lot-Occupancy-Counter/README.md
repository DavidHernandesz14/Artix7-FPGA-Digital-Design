
# Lab 08 | FPGA Parking Lot Occupancy Counter

![FPGA](https://img.shields.io/badge/FPGA-Artix--7-blue)
![Board](https://img.shields.io/badge/Board-Nexys_A7--100T-green)
![Language](https://img.shields.io/badge/Language-Verilog_HDL-orange)
![IDE](https://img.shields.io/badge/IDE-Vivado_2022.2-red)
![Architecture](https://img.shields.io/badge/Architecture-Moore_FSM-purple)
![Design](https://img.shields.io/badge/Design-Sequential_Logic-yellow)
![Counter](https://img.shields.io/badge/Counter-Up_Down-lightgrey)
![Capacity](https://img.shields.io/badge/Capacity-0_to_9_Vehicles-darkgreen)

## Overview

This project implements an FPGA-based parking lot occupancy counter using Verilog HDL and the Xilinx Artix-7 FPGA on the Digilent Nexys A7-100T development board.

The system monitors two binary sensor inputs to determine whether a vehicle is entering or exiting a parking lot.

A nine-state Moore finite state machine analyzes the order in which the sensors are activated and generates independent single-cycle entry and exit signals.

These signals control a four-bit up/down counter that maintains the current number of vehicles inside the parking lot.

The occupancy count is displayed on the onboard seven-segment display.

The implementation integrates finite state machines, sequential storage, sensor input conditioning, bounded arithmetic, and physical FPGA display interfacing.

Developed collaboratively as part of ECE 3300 at California State Polytechnic University, Pomona.

---

## Objectives

- Design a finite state machine for bidirectional vehicle detection.
- Implement a nine-state Moore FSM.
- Analyze sequential sensor activation patterns.
- Distinguish entering and exiting vehicles.
- Generate single-clock-cycle detection signals.
- Reject incomplete vehicle detection sequences.
- Handle reversed sensor movement.
- Integrate a single up/down counter.
- Prevent occupancy counter overflow and underflow.
- Utilize pushbuttons to simulate physical sensors.
- Incorporate pushbutton debouncing.
- Display the current occupancy on a seven-segment display.
- Develop Verilog simulation testbenches.
- Implement an integrated digital system on an FPGA.

---

## Technologies Used

### Software

- Xilinx Vivado 2022.2
- Verilog HDL
- RTL Design
- Finite State Machine Modeling
- Vivado Behavioral Simulation
- Vivado Synthesis
- Vivado Implementation
- Xilinx Design Constraints (XDC)
- Vivado Hardware Manager

### Hardware

- Digilent Nexys A7-100T development board
- Xilinx Artix-7 FPGA
- Onboard 100 MHz oscillator
- Mechanical pushbuttons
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
| System clock | 100 MHz |
| Clock period | 10 ns |
| FSM architecture | Moore |
| Number of FSM states | 9 |
| State register width | 4 bits |
| Sensor inputs | 2 |
| Entry detection outputs | 1 |
| Exit detection outputs | 1 |
| Event pulse duration | One clock cycle |
| Occupancy counter width | 4 bits |
| Minimum occupancy | 0 vehicles |
| Maximum occupancy | 9 vehicles |
| Display representation | Decimal |
| Active display digits | 1 |
| Top-level reset polarity | Active-high |
| Physical I/O connections | 19 |

---

# System Architecture

## Overall Block Diagram

```mermaid
flowchart TD
    A["Pushbutton A"] --> DBA["Debouncer A"]
    B["Pushbutton B"] --> DBB["Debouncer B"]

    DBA -->|"Sensor a"| FSM["Nine-State Moore FSM"]
    DBB -->|"Sensor b"| FSM

    FSM -->|"car_enter"| CTRL["Counter Control Logic"]
    FSM -->|"car_exit"| CTRL

    CTRL -->|"enable"| COUNT["4-bit Up/Down Counter"]
    CTRL -->|"up"| COUNT

    COUNT -->|"Current Occupancy"| CTRL
    COUNT -->|"4-bit Count"| DEC["Seven-Segment Decoder"]

    DEC --> DISP["Seven-Segment Display"]
    AN["Fixed Anode Selection"] --> DISP

    CLK["100 MHz Clock"] --> FSM
    CLK --> DBA
    CLK --> DBB
    CLK --> COUNT

    RST["Reset"] --> FSM
    RST --> COUNT
    RST --> DBA
    RST --> DBB
```

The system consists of four primary functional stages:

1. Sensor input conditioning.
2. Vehicle direction detection.
3. Occupancy counter control.
4. Numerical display encoding.

Each stage performs a separate function while operating within a common integrated digital system.

---

# Parking Lot Sensor Operation

## Overview

The parking lot uses two sensor signals, a and b, to determine the direction of vehicle movement.

The sensors are positioned sequentially along a shared entry and exit path.

A sensor produces logic HIGH when an object is detected and logic LOW when the sensor is inactive.

The order of activation determines whether a vehicle is entering or exiting.

## Conceptual Sensor Layout

```text
Outside Parking Lot                    Inside Parking Lot

                         Gate
                          |
        Sensor A          |          Sensor B
            |             |              |
------------|-------------|--------------|------------

Entering Vehicle  ------------------------->

Exiting Vehicle   <-------------------------
```

The system identifies movement direction by examining the complete sequence of sensor states.

---

## Sensor Input Combinations

| Sensor a | Sensor b | Binary Input | Description |
|---|---|---|---|
| 0 | 0 | 00 | Both sensors inactive |
| 0 | 1 | 01 | Sensor B active |
| 1 | 0 | 10 | Sensor A active |
| 1 | 1 | 11 | Both sensors active |

---

# Vehicle Entry Detection

A vehicle entering the parking lot activates Sensor A before Sensor B.

The complete entry sequence is:

```text
00 -> 10 -> 11 -> 01 -> 00
```

## Entry Sequence

| Stage | Sensor a | Sensor b | Description |
|---|---|---|---|
| 1 | 0 | 0 | No vehicle detected |
| 2 | 1 | 0 | Vehicle reaches Sensor A |
| 3 | 1 | 1 | Vehicle activates both sensors |
| 4 | 0 | 1 | Vehicle passes Sensor A |
| 5 | 0 | 0 | Vehicle passes Sensor B |

After the complete sequence has been recognized, the FSM generates a car_enter pulse.

The occupancy counter increments by one if the parking lot is not already at its configured maximum capacity.

---

# Vehicle Exit Detection

A vehicle exiting the parking lot activates Sensor B before Sensor A.

The complete exit sequence is:

```text
00 -> 01 -> 11 -> 10 -> 00
```

## Exit Sequence

| Stage | Sensor a | Sensor b | Description |
|---|---|---|---|
| 1 | 0 | 0 | No vehicle detected |
| 2 | 0 | 1 | Vehicle reaches Sensor B |
| 3 | 1 | 1 | Vehicle activates both sensors |
| 4 | 1 | 0 | Vehicle passes Sensor B |
| 5 | 0 | 0 | Vehicle passes Sensor A |

After the complete sequence has been recognized, the FSM generates a car_exit pulse.

The occupancy counter decrements by one if the current occupancy is greater than zero.

---

# Finite State Machine Design

## Overview

The parking_fsm module implements a nine-state Moore finite state machine.

The FSM retains information about previously observed sensor combinations and determines whether a valid vehicle entry or exit sequence has occurred.

The output signals depend exclusively on the currently stored state.

This architecture allows the FSM to produce dedicated entry and exit events after a complete sensor sequence has been recognized.

---

## Module Interface

```verilog
module parking_fsm(
    input clk,
    input reset,
    input a,
    input b,
    output reg car_enter,
    output reg car_exit
);
```

| Signal | Direction | Width | Description |
|---|---|---|---|
| clk | Input | 1 bit | System clock |
| reset | Input | 1 bit | Active-high reset |
| a | Input | 1 bit | Conditioned Sensor A signal |
| b | Input | 1 bit | Conditioned Sensor B signal |
| car_enter | Output | 1 bit | Vehicle entry detection pulse |
| car_exit | Output | 1 bit | Vehicle exit detection pulse |

---

## State Encoding

The original FSM defines nine states using four-bit binary encoding.

```verilog
parameter S0 = 4'd0,
          S1 = 4'd1,
          S2 = 4'd2,
          S3 = 4'd3,
          S4 = 4'd4,
          S5 = 4'd5,
          S6 = 4'd6,
          S7 = 4'd7,
          S8 = 4'd8;
```

The minimum state register width is:

$$
\lceil \log_2(9) \rceil = 4
$$

Four bits can represent up to sixteen distinct state encodings.

The retained implementation uses nine of these encodings.

---

## State Definitions

| State | Binary Encoding | Description |
|---|---|---|
| S0 | 0000 | Idle state |
| S1 | 0001 | Sensor A activated first |
| S2 | 0010 | Both sensors active during entry |
| S3 | 0011 | Only Sensor B remains active during entry |
| S4 | 0100 | Sensor B activated first |
| S5 | 0101 | Both sensors active during exit |
| S6 | 0110 | Only Sensor A remains active during exit |
| S7 | 0111 | Completed vehicle entry |
| S8 | 1000 | Completed vehicle exit |

States S1 through S3 track the vehicle entry sequence.

States S4 through S6 track the vehicle exit sequence.

States S7 and S8 generate the corresponding detection events.

---

# State Register

The current state and next state are declared as four-bit registers.

```verilog
reg [3:0] state, next_state;
```

The original state register implementation is:

```verilog
always @(posedge clk or posedge reset) begin
    if(reset)
        state <= S0;
    else
        state <= next_state;
end
```

The state register updates on each rising clock edge.

The reset signal is asynchronous and active-high.

When reset is asserted, the FSM immediately returns to its idle state.

Nonblocking assignments are used to model synchronous state updates.

---

# Next-State Logic

The FSM evaluates the current state and the two sensor inputs.

The input combination is represented using Verilog concatenation:

```verilog
{a,b}
```

A nested case statement determines the next state according to the currently observed sensor combination.

The default next-state assignment is:

```verilog
next_state = state;
```

This allows the state machine to retain its current state when appropriate.

Unrecognized state encodings return to S0 through the default case.

---

## Complete State Transition Table

The following table is derived directly from the retained parking_fsm.v implementation.

| Current State | ab = 00 | ab = 01 | ab = 10 | ab = 11 |
|---|---|---|---|---|
| S0 | S0 | S4 | S1 | S0 |
| S1 | S0 | S0 | S1 | S2 |
| S2 | S0 | S3 | S1 | S2 |
| S3 | S7 | S3 | S0 | S2 |
| S4 | S0 | S4 | S0 | S5 |
| S5 | S0 | S4 | S6 | S5 |
| S6 | S8 | S0 | S6 | S5 |
| S7 | S0 | S0 | S0 | S0 |
| S8 | S0 | S0 | S0 | S0 |

This transition architecture supports normal vehicle movement, stationary sensor conditions, incomplete sequences, and certain reversed movements.

---

# Complete FSM State Diagram

```mermaid
stateDiagram-v2
    [*] --> S0

    state "S0: Idle" as S0
    state "S1: Entry A active" as S1
    state "S2: Entry both active" as S2
    state "S3: Entry B active" as S3
    state "S4: Exit B active" as S4
    state "S5: Exit both active" as S5
    state "S6: Exit A active" as S6
    state "S7: car_enter = 1" as S7
    state "S8: car_exit = 1" as S8

    S0 --> S0: 00 or 11
    S0 --> S1: 10
    S0 --> S4: 01

    S1 --> S1: 10
    S1 --> S2: 11
    S1 --> S0: 00 or 01

    S2 --> S2: 11
    S2 --> S3: 01
    S2 --> S1: 10
    S2 --> S0: 00

    S3 --> S3: 01
    S3 --> S7: 00
    S3 --> S2: 11
    S3 --> S0: 10

    S4 --> S4: 01
    S4 --> S5: 11
    S4 --> S0: 00 or 10

    S5 --> S5: 11
    S5 --> S6: 10
    S5 --> S4: 01
    S5 --> S0: 00

    S6 --> S6: 10
    S6 --> S8: 00
    S6 --> S5: 11
    S6 --> S0: 01

    S7 --> S0: Any input
    S8 --> S0: Any input
```

The transition labels represent the binary sensor combination ab.

Only states S7 and S8 produce asserted detection outputs.

The asynchronous reset returns the FSM to S0 from any state.

---

# Vehicle Entry State Progression

```mermaid
flowchart LR
    S0["S0: Idle"] -->|"10"| S1["S1: Sensor A"]
    S1 -->|"11"| S2["S2: Both Sensors"]
    S2 -->|"01"| S3["S3: Sensor B"]
    S3 -->|"00"| S7["S7: car_enter = 1"]
    S7 --> S0
```

## Entry Detection Example

| Sample | Sensor Input | State After Rising Edge | car_enter | car_exit |
|---|---|---|---|---|
| Initial | 00 | S0 | 0 | 0 |
| 1 | 10 | S1 | 0 | 0 |
| 2 | 11 | S2 | 0 | 0 |
| 3 | 01 | S3 | 0 | 0 |
| 4 | 00 | S7 | 1 | 0 |
| 5 | 00 | S0 | 0 | 0 |

The entry output remains asserted for one clock cycle during state S7.

The occupancy counter processes this event at the following rising clock edge.

---

# Vehicle Exit State Progression

```mermaid
flowchart LR
    S0["S0: Idle"] -->|"01"| S4["S4: Sensor B"]
    S4 -->|"11"| S5["S5: Both Sensors"]
    S5 -->|"10"| S6["S6: Sensor A"]
    S6 -->|"00"| S8["S8: car_exit = 1"]
    S8 --> S0
```

## Exit Detection Example

| Sample | Sensor Input | State After Rising Edge | car_enter | car_exit |
|---|---|---|---|---|
| Initial | 00 | S0 | 0 | 0 |
| 1 | 01 | S4 | 0 | 0 |
| 2 | 11 | S5 | 0 | 0 |
| 3 | 10 | S6 | 0 | 0 |
| 4 | 00 | S8 | 0 | 1 |
| 5 | 00 | S0 | 0 | 0 |

The exit output remains asserted for one clock cycle during state S8.

The occupancy counter processes this event at the following rising clock edge.

---

# Moore Output Logic

The FSM uses separate combinational output logic.

```verilog
always @(*) begin
    car_enter = 0;
    car_exit = 0;

    case(state)
        S7: car_enter = 1;
        S8: car_exit = 1;

        default: begin
            car_enter = 0;
            car_exit = 0;
        end
    endcase
end
```

The output signals depend exclusively on the current state.

This defines the FSM as a Moore state machine.

## Output Truth Table

| Current State | car_enter | car_exit |
|---|---|---|
| S0 | 0 | 0 |
| S1 | 0 | 0 |
| S2 | 0 | 0 |
| S3 | 0 | 0 |
| S4 | 0 | 0 |
| S5 | 0 | 0 |
| S6 | 0 | 0 |
| S7 | 1 | 0 |
| S8 | 0 | 1 |

The entry and exit outputs cannot both be asserted during normal operation.

---

# Single-Cycle Event Generation

States S7 and S8 unconditionally transition back to S0.

```verilog
S7: next_state = S0;

S8: next_state = S0;
```

As a result, each detection state remains active for one system clock cycle during normal operation.

At a 100 MHz system clock:

$$
T = \frac{1}{100,000,000}
$$

$$
T = 10\text{ ns}
$$

The nominal vehicle detection pulse duration is therefore 10 ns.

These pulses provide clock-enable events for the occupancy counter.

The FSM and counter operate using the same system clock rather than treating the detection outputs as separate clocks.

---

# Invalid and Reversed Sensor Sequences

The state machine includes transitions that prevent certain incomplete movements from being counted as completed vehicle entries or exits.

## Incomplete Entry

```text
00 -> 10 -> 00
```

State progression:

```text
S0 -> S1 -> S0
```

Neither detection output is asserted.

The occupancy count remains unchanged.

## Incomplete Exit

```text
00 -> 01 -> 00
```

State progression:

```text
S0 -> S4 -> S0
```

Neither detection output is asserted.

## Reversed Entry Movement

```text
00 -> 10 -> 11 -> 10 -> 00
```

State progression:

```text
S0 -> S1 -> S2 -> S1 -> S0
```

The vehicle initially moves toward the parking lot but reverses before completing the entry sequence.

The FSM does not generate a completed entry event.

## Reversed Exit Movement

```text
00 -> 01 -> 11 -> 01 -> 00
```

State progression:

```text
S0 -> S4 -> S5 -> S4 -> S0
```

The FSM does not generate a completed exit event.

## Simultaneous Sensor Activation

```text
00 -> 11 -> 00
```

The FSM remains in S0 because it has not observed which sensor was activated first.

No vehicle event is generated.

## Stationary Sensor Conditions

The FSM includes self-transitions that allow a vehicle to remain at a particular sensor position across multiple clock cycles.

For example:

```text
00 -> 10 -> 10 -> 11 -> 11 -> 01 -> 00
```

The repeated sensor combinations do not independently increment the occupancy counter.

Only the completed sequence generates an entry event.

---

## Pedestrian Detection Considerations

The laboratory introduces the possibility of distinguishing vehicle movement from incomplete sensor activity.

The retained FSM rejects several incomplete and unexpected sensor patterns.

However, the design does not measure object size, travel speed, sensor activation duration, or object classification.

A pedestrian or other object producing the same complete sensor sequence as a vehicle could therefore be counted as a vehicle.

The implementation is a directional sequence detector rather than a complete vehicle classification system.

---

# Top-Level Parking System

## Module Interface

The parking module integrates the FSM, pushbutton conditioning, occupancy counter, and display decoder.

```verilog
module parking(
    input clk,
    input reset,
    input btnA,
    input btnB,
    output [6:0] seg,
    output [7:0] an
);
```

| Signal | Direction | Width | Description |
|---|---|---|---|
| clk | Input | 1 bit | System clock |
| reset | Input | 1 bit | Active-high system reset |
| btnA | Input | 1 bit | Pushbutton simulating Sensor A |
| btnB | Input | 1 bit | Pushbutton simulating Sensor B |
| seg | Output | 7 bits | Active-low segment outputs |
| an | Output | 8 bits | Active-low anode outputs |

---

## Internal Signals

```verilog
wire a, b;
wire car_enter, car_exit;
wire reset_n;
wire enable, up;
wire [3:0] count;
```

| Signal | Width | Description |
|---|---|---|
| a | 1 bit | Conditioned Sensor A |
| b | 1 bit | Conditioned Sensor B |
| car_enter | 1 bit | Vehicle entry event |
| car_exit | 1 bit | Vehicle exit event |
| reset_n | 1 bit | Active-low reset |
| enable | 1 bit | Occupancy counter update enable |
| up | 1 bit | Counter direction |
| count | 4 bits | Current parking lot occupancy |

The occupancy count is an internal signal and is not directly exposed as a top-level output in the retained hardware implementation.

---

# Reset Architecture

The top-level reset input is active-high.

Supporting counter and debouncer modules use active-low reset signals.

The original design performs the required polarity conversion:

```verilog
assign reset_n = ~reset;
```

| reset | reset_n | System Condition |
|---|---|---|
| 0 | 1 | Normal operation |
| 1 | 0 | Reset asserted |

The active-high reset is supplied directly to the parking FSM.

The inverted reset signal is supplied to the counter and debouncer modules.

---

# Pushbutton Conditioning

## Overview

The physical FPGA pushbuttons simulate the two parking lot sensors.

Mechanical buttons can produce bouncing transitions when pressed or released.

Without input conditioning, these transitions may produce unexpected FSM state changes.

The retained top-level implementation instantiates two debouncer_delayed modules.

## Original Debouncer Integration

```verilog
debouncer_delayed DB_A (
    .clk(clk),
    .reset_n(reset_n),
    .noisy(btnA),
    .debounced(a)
);

debouncer_delayed DB_B (
    .clk(clk),
    .reset_n(reset_n),
    .noisy(btnB),
    .debounced(b)
);
```

Each debouncer processes one physical pushbutton input.

The resulting conditioned signals are forwarded to the parking FSM.

## Input Conditioning Architecture

```mermaid
flowchart LR
    A["Raw Button A"] --> DA["Debouncer A"]
    B["Raw Button B"] --> DB["Debouncer B"]

    DA -->|"a"| FSM["Parking FSM"]
    DB -->|"b"| FSM

    CLK["Clock"] --> DA
    CLK --> DB

    RST["reset_n"] --> DA
    RST --> DB
```

Unlike the single-pulse button control used in previous laboratories, the sensor interface requires conditioned signal levels.

The FSM must be able to observe both sensors remaining active across multiple clock cycles.

The debouncer_delayed implementation is an external supporting dependency referenced by the retained source code.

Its original Verilog source is not included in the current laboratory file collection.

---

# Parking FSM Integration

```verilog
parking_fsm FSM (
    .clk(clk),
    .reset(reset),
    .a(a),
    .b(b),
    .car_enter(car_enter),
    .car_exit(car_exit)
);
```

The FSM receives the conditioned sensor signals.

It generates the entry and exit control events required by the occupancy counter.

---

# Occupancy Counter Control

## Overview

A single up/down counter maintains the current number of vehicles inside the parking lot.

The counter direction and enable signals are generated from the FSM outputs.

The implemented occupancy range is restricted to zero through nine vehicles.

This allows the current occupancy to be displayed using a single decimal digit.

## Direction Control

```verilog
assign up = car_enter;
```

When car_enter is asserted, the counter direction is upward.

When car_exit is asserted and car_enter is deasserted, the counter direction is downward.

The counter only updates when its enable signal is asserted.

---

## Counter Enable Logic

```verilog
assign enable =
    (car_enter && !car_exit && count < 9) ||
    (car_exit && !car_enter && count > 0);
```

This logic performs three important functions:

1. Allows incrementing only when occupancy is below nine.
2. Allows decrementing only when occupancy is above zero.
3. Prevents counting when both event signals are simultaneously asserted.

## Counter Control Truth Table

| car_enter | car_exit | Current Count | enable | Operation |
|---|---|---|---|---|
| 0 | 0 | Any | 0 | Hold |
| 1 | 0 | 0-8 | 1 | Increment |
| 1 | 0 | 9 | 0 | Hold |
| 0 | 1 | 1-9 | 1 | Decrement |
| 0 | 1 | 0 | 0 | Hold |
| 1 | 1 | Any | 0 | Hold |

The occupancy limits are enforced through external counter-enable logic.

---

# Overflow and Underflow Protection

## Counter Overflow

A four-bit unsigned counter can normally represent:

$$
0 \leq count \leq 15
$$

However, the retained parking system intentionally limits occupancy to:

$$
0 \leq count \leq 9
$$

When the occupancy reaches nine, further entry events do not increment the counter.

```text
Current occupancy = 9
Vehicle entry detected
Counter enable = 0
New occupancy = 9
```

## Counter Underflow

When the occupancy is zero, exit events do not decrement the counter.

```text
Current occupancy = 0
Vehicle exit detected
Counter enable = 0
New occupancy = 0
```

This prevents the four-bit counter from wrapping from zero to fifteen.

## Mathematical Occupancy Model

For valid entry events:

$$
C_{next}=\min(C_{current}+1,9)
$$

For valid exit events:

$$
C_{next}=\max(C_{current}-1,0)
$$

When no event occurs:

$$
C_{next}=C_{current}
$$

The implemented system therefore behaves as a bounded occupancy counter.

The design does not physically prevent vehicles from entering a full parking lot. It only prevents the displayed occupancy count from exceeding its configured limit.

---

# Up/Down/Load Counter

## Overview

The udl_counter module is a reusable parameterized sequential circuit that supports incrementing, decrementing, parallel loading, and reset.

The parking application configures the module to four bits.

## Module Interface

```verilog
module udl_counter
#(parameter BITS = 4)(
    input clk,
    input reset_n,
    input enable,
    input up,
    input load,
    input [BITS - 1:0] D,
    output [BITS - 1:0] Q
);
```

| Signal | Direction | Description |
|---|---|---|
| clk | Input | System clock |
| reset_n | Input | Active-low asynchronous reset |
| enable | Input | Counter update enable |
| up | Input | Increment/decrement direction |
| load | Input | Parallel-load control |
| D | Input | Parallel-load data |
| Q | Output | Current counter value |

---

## Sequential Counter Logic

```verilog
always @(posedge clk, negedge reset_n)
begin
    if (~reset_n)
        Q_reg <= 'b0;
    else if(enable)
        Q_reg <= Q_next;
    else
        Q_reg <= Q_reg;
end
```

The counter uses an active-low asynchronous reset.

When enable is asserted, the counter stores its computed next value.

When enable is deasserted, the current value is retained.

---

## Combinational Next-State Logic

```verilog
always @(Q_reg, up, load, D)
begin
    Q_next = Q_reg;

    casex({load,up})
        2'b00: Q_next = Q_reg - 1;
        2'b01: Q_next = Q_reg + 1;
        2'b1x: Q_next = D;
        default: Q_next = Q_reg;
    endcase
end
```

The next-state logic selects the appropriate counter operation.

## Counter Operation Table

Assuming reset is inactive:

| enable | load | up | Operation |
|---|---|---|---|
| 0 | X | X | Hold current value |
| 1 | 0 | 0 | Decrement |
| 1 | 0 | 1 | Increment |
| 1 | 1 | X | Load D |

Reset overrides the normal counter operations.

---

## Counter Instantiation

```verilog
udl_counter #(.BITS(4)) COUNTER (
    .clk(clk),
    .reset_n(reset_n),
    .enable(enable),
    .up(up),
    .load(1'b0),
    .D(4'b0000),
    .Q(count)
);
```

The parking application permanently disables the parallel-load operation.

The load-data input is connected to zero.

The module operates exclusively as an up/down occupancy counter.

---

# Counter Feedback Architecture

```mermaid
flowchart LR
    ENTER["car_enter"] --> CTRL["Direction and Enable Logic"]
    EXIT["car_exit"] --> CTRL

    CTRL -->|"up"| COUNT["4-bit Counter"]
    CTRL -->|"enable"| COUNT

    CLK["Clock"] --> COUNT
    RESET["reset_n"] --> COUNT

    COUNT -->|"Current Count"| CTRL
    COUNT --> DISP["Seven-Segment Decoder"]
```

The current occupancy is fed back into the control logic.

This feedback allows the system to determine whether an additional increment or decrement is permitted.

---

# Seven-Segment Display

## Overview

The parking system displays the current occupancy using one seven-segment digit.

Because the occupancy is restricted to zero through nine, a separate binary-to-BCD converter is unnecessary.

The four-bit counter output directly represents a valid decimal digit.

---

## Seven-Segment Decoder

The seven_seg module converts the four-bit numerical input into active-low seven-segment signals.

```verilog
module seven_seg(
    input [3:0] num,
    output reg [6:0] seg
);
```

## Original Decoder Implementation

```verilog
always @(*) begin
    case (num)
        4'd0: seg = 7'b1000000;
        4'd1: seg = 7'b1111001;
        4'd2: seg = 7'b0100100;
        4'd3: seg = 7'b0110000;
        4'd4: seg = 7'b0011001;
        4'd5: seg = 7'b0010010;
        4'd6: seg = 7'b0000010;
        4'd7: seg = 7'b1111000;
        4'd8: seg = 7'b0000000;
        4'd9: seg = 7'b0010000;
        default: seg = 7'b1111111;
    endcase
end
```

The decoder supports decimal digits zero through nine.

Unsupported input values produce a blank display pattern.

---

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

The segment output follows the ordering:

```text
seg[6:0] = gfedcba
```

A logic zero illuminates the corresponding segment.

A logic one disables it.

## Segment Encoding Table

| Occupancy | Binary Value | Active-Low Segment Pattern |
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
| Invalid | 1010-1111 | 1111111 |

---

## Display Integration

```verilog
seven_seg DISPLAY (
    .num(count),
    .seg(seg)
);
```

The decoder continuously receives the current occupancy value.

Whenever the stored count changes, the segment output updates combinationally.

---

## Anode Selection

```verilog
assign an = 8'b11111110;
```

The active-low anode assignment enables AN0 and disables the remaining seven display digits.

| Anode | Status |
|---|---|
| AN0 | Enabled |
| AN1 | Disabled |
| AN2 | Disabled |
| AN3 | Disabled |
| AN4 | Disabled |
| AN5 | Disabled |
| AN6 | Disabled |
| AN7 | Disabled |

Because the design uses a single display digit, an automatic display refresh counter is not required.

The retained top-level implementation does not expose or constrain a decimal point output.

---

# Supporting Timer Module

## Overview

The retained timer_parameter module implements a configurable terminal-count timer.

Its default terminal value is 1,999,999.

```verilog
module timer_parameter
#(parameter FINAL_VALUE = 1999999)(
    input clk,
    input reset_n,
    input enable,
    output done
);
```

## Original Timer Logic

```verilog
reg [31:0] count;

always @(posedge clk or negedge reset_n) begin
    if (!reset_n)
        count <= 0;
    else if (enable && !done)
        count <= count + 1;
end

assign done = (count == FINAL_VALUE);
```

The timer increments while enabled until its terminal count is reached.

Unlike a continuously repeating timer, this implementation stops incrementing when done becomes asserted.

The done signal remains asserted until the timer is reset.

## Nominal Timing Calculation

For a 100 MHz system clock:

$$
T_{clk}=10\text{ ns}
$$

Starting from zero, reaching the configured terminal value requires 1,999,999 enabled clock increments.

$$
T_{terminal}=1,999,999(10\text{ ns})
$$

$$
T_{terminal}=19.99999\text{ ms}
$$

The nominal terminal-count interval is approximately 20 ms.

## Module Usage

The timer_parameter module is preserved as part of the original retained laboratory files.

It is not directly instantiated by parking.v.

It may be associated with the supporting input-conditioning circuitry, but its exact relationship to the unavailable debouncer_delayed implementation cannot be confirmed from the retained files.

---

# Alternative Seven-Segment Decoder

The retained source collection also includes sseg.v.

This module provides the same decimal digit encoding behavior as seven_seg.v, using the same input and output widths.

| Module | Status |
|---|---|
| seven_seg | Instantiated by parking.v |
| sseg | Retained alternative implementation |

The alternative decoder is preserved for completeness.

It is not instantiated by the final parking system.

---

# FPGA Hardware Implementation

## Board Controls

| Board Component | Verilog Port | Function |
|---|---|---|
| 100 MHz oscillator | clk | System clock |
| Pushbutton A | btnA | Simulated Sensor A |
| Pushbutton B | btnB | Simulated Sensor B |
| Center pushbutton | reset | Reset occupancy and FSM |
| CA-CG | seg[6:0] | Numerical display |
| AN0-AN7 | an[7:0] | Display digit selection |

The system does not require physical slide switches or external sensors for the laboratory demonstration.

The two sensor inputs are simulated using onboard pushbuttons.

---

# FPGA Pin Constraints

The original parking_constraints.xdc file defines the physical FPGA connections and clock timing requirements.

All assigned interfaces utilize LVCMOS33 signaling.

## Clock Configuration

```tcl
set_property PACKAGE_PIN E3 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 10.000 [get_ports clk]
```

The 10 ns clock period corresponds to the nominal 100 MHz onboard oscillator.

---

## Pushbutton Pin Assignments

| Function | Verilog Port | Package Pin | I/O Standard |
|---|---|---|---|
| Sensor A | btnA | P17 | LVCMOS33 |
| Sensor B | btnB | M17 | LVCMOS33 |
| Center reset button | reset | N17 | LVCMOS33 |

## Original Pushbutton Constraints

```tcl
set_property PACKAGE_PIN P17 [get_ports btnA]
set_property IOSTANDARD LVCMOS33 [get_ports btnA]

set_property PACKAGE_PIN M17 [get_ports btnB]
set_property IOSTANDARD LVCMOS33 [get_ports btnB]

set_property PACKAGE_PIN N17 [get_ports reset]
set_property IOSTANDARD LVCMOS33 [get_ports reset]
```

The center pushbutton is configured as the system reset.

Unlike some previous laboratory implementations, this design does not use the dedicated CPU reset button.

---

## Seven-Segment Pin Assignments

| Segment | Verilog Port | Package Pin | I/O Standard |
|---|---|---|---|
| CA | seg[0] | T10 | LVCMOS33 |
| CB | seg[1] | R10 | LVCMOS33 |
| CC | seg[2] | K16 | LVCMOS33 |
| CD | seg[3] | K13 | LVCMOS33 |
| CE | seg[4] | P15 | LVCMOS33 |
| CF | seg[5] | T11 | LVCMOS33 |
| CG | seg[6] | L18 | LVCMOS33 |

## Anode Pin Assignments

| Anode | Verilog Port | Package Pin | I/O Standard |
|---|---|---|---|
| AN0 | an[0] | J17 | LVCMOS33 |
| AN1 | an[1] | J18 | LVCMOS33 |
| AN2 | an[2] | T9 | LVCMOS33 |
| AN3 | an[3] | J14 | LVCMOS33 |
| AN4 | an[4] | P14 | LVCMOS33 |
| AN5 | an[5] | T14 | LVCMOS33 |
| AN6 | an[6] | K2 | LVCMOS33 |
| AN7 | an[7] | U13 | LVCMOS33 |

## Physical I/O Summary

| Interface | Number of Pins |
|---|---|
| System clock | 1 |
| Sensor pushbuttons | 2 |
| Reset pushbutton | 1 |
| Segment controls | 7 |
| Anode controls | 8 |
| Total | 19 |

The original constraint file is preserved without modifications.

---

# Behavioral Simulation

## Original Testbench

The parking_tb module applies entry and exit sensor sequences to the parking system.

The testbench uses a simulation timescale of:

```verilog
`timescale 1ns / 1ps
```

## Signal Declarations

```verilog
reg clk = 0, reset = 0, a = 0, b = 0;
wire [7:0] count;

always #5 clk = ~clk;

parking uut (clk, reset, a, b, count);
```

The simulation clock toggles every 5 ns.

The resulting clock period is:

$$
T_{clk}=10\text{ ns}
$$

The simulated clock frequency is:

$$
f_{clk}=100\text{ MHz}
$$

---

## Original Input Stimulus

```verilog
initial begin
    reset = 1; #10;
    reset = 0; #10;

    // Car enters
    {a,b} = 2'b10; #10;
    {a,b} = 2'b11; #10;
    {a,b} = 2'b01; #10;
    {a,b} = 2'b00; #20;

    // Car exits
    {a,b} = 2'b01; #10;
    {a,b} = 2'b11; #10;
    {a,b} = 2'b10; #10;
    {a,b} = 2'b00; #20;

    #10;
    $finish;
end
```

The testbench applies a complete entry sequence followed by a complete exit sequence.

The simulation stimulus begins with a reset operation.

---

## Intended Simulation Timeline

| Simulation Time | Sensor Input | Intended Scenario |
|---|---|---|
| 0 ns | 00 | Reset asserted |
| 10 ns | 00 | Reset released |
| 20 ns | 10 | Entry begins |
| 30 ns | 11 | Both sensors active |
| 40 ns | 01 | Entry continues |
| 50 ns | 00 | Entry completes |
| 70 ns | 01 | Exit begins |
| 80 ns | 11 | Both sensors active |
| 90 ns | 10 | Exit continues |
| 100 ns | 00 | Exit completes |
| 130 ns | 00 | Simulation terminates |

The intended final occupancy sequence is:

```text
Initial occupancy: 0
After vehicle entry: 1
After vehicle exit: 0
```

These values represent the intended functional behavior when valid conditioned sensor sequences reach the FSM.

They are not newly captured simulation results.

---

## Retained Testbench Compatibility

The original parking_tb.v testbench uses a positional module instantiation with five connected signals:

```verilog
parking uut (clk, reset, a, b, count);
```

However, the retained final parking.v module exposes six ports:

```text
clk
reset
btnA
btnB
seg
an
```

The final hardware implementation contains an internal four-bit occupancy count rather than a direct eight-bit count output.

This indicates that the retained testbench was likely associated with an earlier revision of the parking system.

The original testbench therefore cannot be directly used as a compatible simulation top for the retained final hardware module without resolving this interface difference.

Additionally, the stimulus changes sensor values at nanosecond intervals. A physical pushbutton debouncer may require considerably longer stable input intervals.

The exact simulation timing requirements depend on the unavailable debouncer_delayed implementation.

Both original files are preserved without modifications.

---

# Expected Functional Verification

The following cases describe the intended system-level behavior derived from the FSM and counter logic.

## Vehicle Detection Tests

| Test | Sensor Sequence | Expected Event |
|---|---|---|
| 1 | 00 | None |
| 2 | 00-10-11-01-00 | car_enter |
| 3 | 00-01-11-10-00 | car_exit |
| 4 | 00-10-00 | None |
| 5 | 00-01-00 | None |
| 6 | 00-11-00 | None |
| 7 | 00-10-11-10-00 | None |
| 8 | 00-01-11-01-00 | None |
| 9 | 00-10-10-11-01-00 | car_enter |
| 10 | 00-01-11-11-10-00 | car_exit |

## Occupancy Counter Tests

| Initial Count | Event | Expected New Count |
|---|---|---|
| Unknown | Reset | 0 |
| 0 | Entry | 1 |
| 1 | Entry | 2 |
| 2 | Entry | 3 |
| 3 | Exit | 2 |
| 2 | Exit | 1 |
| 1 | Exit | 0 |
| 0 | Exit | 0 |
| 8 | Entry | 9 |
| 9 | Entry | 9 |
| 9 | Exit | 8 |
| 5 | No event | 5 |
| 5 | Reset | 0 |

These cases illustrate directional detection, occupancy updates, data retention, and count boundary protection.

---

# Expected FPGA Hardware Demonstrations

## Test 1: System Reset

1. Press the center reset pushbutton.
2. Release the reset button.
3. Observe the seven-segment display.

Expected display:

```text
0
```

The occupancy counter returns to zero and the FSM returns to its idle state.

---

## Test 2: Vehicle Entry

Starting with both sensor buttons released:

1. Press and hold Sensor A.
2. Press Sensor B while continuing to hold Sensor A.
3. Release Sensor A while holding Sensor B.
4. Release Sensor B.

The resulting sequence is:

```text
00 -> 10 -> 11 -> 01 -> 00
```

Starting from zero, the expected display is:

```text
1
```

Each sensor condition should be maintained long enough for the corresponding debouncer output to settle.

---

## Test 3: Additional Vehicle Entry

Repeat the complete entry sequence.

Expected display progression:

```text
1 -> 2
```

Each completed entry sequence increases the occupancy by one until the configured limit is reached.

---

## Test 4: Vehicle Exit

Starting with both sensor buttons released:

1. Press and hold Sensor B.
2. Press Sensor A while continuing to hold Sensor B.
3. Release Sensor B while holding Sensor A.
4. Release Sensor A.

The resulting sequence is:

```text
00 -> 01 -> 11 -> 10 -> 00
```

Starting from an occupancy of two:

```text
2 -> 1
```

---

## Test 5: Incomplete Sensor Activation

1. Press Sensor A.
2. Release Sensor A without activating Sensor B.

The resulting sequence is:

```text
00 -> 10 -> 00
```

Expected result:

The displayed occupancy remains unchanged.

---

## Test 6: Reversed Vehicle Movement

Apply the following sequence:

```text
00 -> 10 -> 11 -> 10 -> 00
```

Expected result:

No completed entry event is generated.

The occupancy remains unchanged.

---

## Test 7: Minimum Occupancy Protection

1. Reset the occupancy counter.
2. Apply a complete vehicle exit sequence.

Expected result:

```text
0 -> 0
```

The counter does not wrap to fifteen.

---

## Test 8: Maximum Occupancy Protection

1. Reset the system.
2. Apply nine complete vehicle entry sequences.
3. Apply one additional entry sequence.

Expected result:

```text
0 -> 1 -> 2 -> 3 -> 4 -> 5 -> 6 -> 7 -> 8 -> 9 -> 9
```

The counter remains at nine after reaching its configured maximum.

---

# Hierarchical Module Organization

```mermaid
flowchart TD
    TOP["parking"] --> FSM["parking_fsm"]
    TOP --> DA["debouncer_delayed DB_A"]
    TOP --> DB["debouncer_delayed DB_B"]
    TOP --> CTRL["Counter Control Logic"]
    TOP --> COUNT["udl_counter"]
    TOP --> DISP["seven_seg"]
    TOP --> AN["Fixed Anode Assignment"]

    FSM --> STATE["State Register"]
    FSM --> NEXT["Next-State Logic"]
    FSM --> OUT["Moore Output Logic"]

    COUNT --> REG["Counter Register"]
    COUNT --> ARITH["Increment / Decrement Logic"]
```

The top-level parking module integrates independent reusable hardware blocks.

The retained timer_parameter and sseg modules are not directly instantiated by the top-level module.

---

# Repository Structure

```text
08-Parking-Lot-Occupancy-Counter/
|
|-- README.md
|
|-- parking.v
|-- parking_fsm.v
|
|-- udl_counter.v
|-- timer_parameter.v
|
|-- seven_seg.v
|-- sseg.v
|
|-- parking_tb.v
|
`-- parking_constraints.xdc
```

---

## Source Code Documentation

### Core System Modules

| File | Description |
|---|---|
| [parking.v](./parking.v) | Integrated parking occupancy system |
| [parking_fsm.v](./parking_fsm.v) | Nine-state Moore vehicle detection FSM |

### Supporting Sequential Modules

| File | Description |
|---|---|
| [udl_counter.v](./udl_counter.v) | Parameterized up/down/load counter |
| [timer_parameter.v](./timer_parameter.v) | Parameterized terminal-count timer |

### Display Modules

| File | Description |
|---|---|
| [seven_seg.v](./seven_seg.v) | Active decimal seven-segment decoder |
| [sseg.v](./sseg.v) | Retained alternative decimal decoder |

### Simulation and Constraints

| File | Description |
|---|---|
| [parking_tb.v](./parking_tb.v) | Original vehicle entry and exit stimulus |
| [parking_constraints.xdc](./parking_constraints.xdc) | Clock, pushbutton, segment, and anode pin assignments |

All eight available original laboratory files are preserved.

Duplicate-download filename suffixes have been removed for repository organization without altering the original source contents.

---

## External Supporting Dependencies

| Module | Required Instances | Purpose |
|---|---|---|
| debouncer_delayed | 2 | Condition simulated sensor inputs |

The final parking module references two instances of the debouncer_delayed module.

The original implementation of this dependency is not included in the current retained file collection.

A compatible version is required before the complete top-level system can be independently elaborated and synthesized.

---

# Build and Run

## Requirements

- Xilinx Vivado 2022.2
- Digilent Nexys A7-100T development board
- USB programming cable
- Included Verilog design files
- Included XDC constraint file
- Compatible debouncer_delayed module

---

## Vivado Project Configuration

1. Open Xilinx Vivado.
2. Create a new RTL project.
3. Select xc7a100tcsg324-1 as the target device.
4. Add parking.v as a design source.
5. Add parking_fsm.v.
6. Add udl_counter.v.
7. Add seven_seg.v.
8. Import the required debouncer_delayed implementation.
9. Add any additional dependencies required by the debouncer.
10. Add parking_constraints.xdc as a constraint source.
11. Set parking as the top-level module.
12. Verify that all referenced modules resolve correctly.
13. Run synthesis.
14. Run implementation.
15. Generate the bitstream.

The retained source collection requires the external debouncer dependency before a complete standalone build can be reproduced.

---

## FPGA Programming

1. Connect the Nexys A7-100T development board.
2. Open Vivado Hardware Manager.
3. Select Auto Connect.
4. Program the FPGA with the generated bitstream.
5. Press the center reset button.
6. Apply the entry sensor sequence.
7. Observe the occupancy increment.
8. Apply the exit sensor sequence.
9. Observe the occupancy decrement.
10. Verify incomplete sequences and counter boundaries.

---

## Simulation Configuration

The parking_fsm module can be examined independently because it does not reference external RTL modules.

The original parking_tb.v file is retained for documentation of the original simulation stimulus.

Before reproducing the complete integrated simulation, the testbench interface must correspond to the selected version of parking.v.

Recommended waveform signals include:

| Signal | Purpose |
|---|---|
| clk | Clock timing |
| reset | System initialization |
| btnA | Raw Sensor A input |
| btnB | Raw Sensor B input |
| a | Conditioned Sensor A |
| b | Conditioned Sensor B |
| state | Current FSM state |
| next_state | Computed next FSM state |
| car_enter | Entry event |
| car_exit | Exit event |
| enable | Counter update permission |
| up | Counter direction |
| count | Stored occupancy |
| seg | Segment output pattern |
| an | Active display selection |

---

# Functional Validation

The original laboratory assignment received full academic credit.

The retained files document the original parking occupancy design, finite state machine, counter logic, display encoding, simulation stimulus, and hardware constraints.

Static source review covers:

- Nine-state Moore FSM architecture
- Vehicle entry sequence recognition
- Vehicle exit sequence recognition
- Single-cycle event generation
- State retention during stationary sensor conditions
- Incomplete sequence rejection
- Reversed sensor movement handling
- Independent entry and exit outputs
- Parameterized up/down counter integration
- Counter overflow protection
- Counter underflow protection
- Reset polarity conversion
- Pushbutton conditioning interfaces
- Decimal seven-segment encoding
- Physical FPGA pin assignments
- System clock timing configuration

The original testbench is stimulus-based and does not include automatic assertions or a self-checking error counter.

The retained testbench interface differs from the final top-level hardware module.

The external debouncer_delayed implementation is not included in the retained source collection.

The documented state diagrams and expected results are derived from the retained Verilog implementation and original laboratory requirements.

No new Vivado simulation, synthesis, timing analysis, or physical FPGA verification has been performed for this portfolio.

Original waveform screenshots and hardware demonstration videos are not included in the current retained file collection.

---

# Engineering Skills Demonstrated

## Finite State Machine Design

- Moore state machine architecture
- Multi-input state transition logic
- Binary state encoding
- State transition diagrams
- State transition tables
- Sequential state registers
- Combinational next-state logic
- State-dependent output generation
- Single-cycle event generation
- Invalid sequence handling

## Sequential Digital Logic

- Clock-driven storage
- Asynchronous reset
- Clock-enable control
- Up/down counters
- Data retention
- Counter direction control
- Feedback-based control logic
- Bounded counting
- Overflow and underflow prevention

## Sensor Processing

- Binary sensor interfacing
- Directional movement detection
- Sequential sensor activation
- Input debouncing
- Sensor history tracking
- Incomplete movement rejection
- Reversed movement handling

## Verilog HDL

- Behavioral modeling
- Structural modeling
- Sequential always blocks
- Combinational always blocks
- Parameterized modules
- Named port connections
- Blocking and nonblocking assignments
- Nested case statements
- Conditional expressions
- Continuous assignments
- Hierarchical RTL integration

## FPGA Hardware Development

- Physical pushbutton interfacing
- Seven-segment display control
- Active-low segment encoding
- Active-low anode selection
- XDC constraint development
- Package pin assignment
- System clock configuration
- RTL synthesis workflow
- FPGA implementation
- Hardware programming

## Engineering Verification

- State transition analysis
- Behavioral simulation planning
- Verilog testbench development
- Sensor stimulus generation
- Functional test planning
- Boundary-condition analysis
- Hardware interface documentation
- System integration

---

# Relationship to Previous Laboratories

```mermaid
flowchart LR
    A["Lab 00: Multiplexers"] --> B["Lab 01: Arithmetic"]
    B --> C["Lab 02: Binary-to-BCD"]
    C --> D["Lab 03: Display Building Blocks"]
    D --> E["Lab 04: Registers"]
    E --> F["Lab 05: Display Drivers"]
    F --> G["Lab 06: Stopwatch"]
    G --> H["Lab 07: FSMs"]
    H --> I["Lab 08: Parking Occupancy"]
```

Lab 00 introduced hierarchical combinational circuits.

Lab 01 introduced arithmetic hardware.

Lab 02 introduced decimal numerical representation.

Lab 03 introduced reusable display building blocks.

Lab 04 introduced registers, sequential storage, and pushbutton control.

Lab 05 introduced automatic display multiplexing and up/down/load counter applications.

Lab 06 integrated counters and timing logic into a digital stopwatch.

Lab 07 introduced finite state machines and binary sequence detection.

Lab 08 integrates state-based control, directional sensor recognition, bounded counting, and physical display interfacing into a practical digital system.

---

# Potential Applications

The concepts demonstrated in this laboratory are applicable to:

- Automated parking occupancy systems
- Vehicle entry and exit monitoring
- Building occupancy counters
- Bidirectional object detection
- Industrial conveyor monitoring
- Access control systems
- Traffic monitoring
- Digital event counters
- Embedded sensor interfaces
- FPGA-based control systems
- Automated inventory tracking

---

# Potential Future Improvements

The retained academic implementation provides a foundation for more advanced occupancy monitoring systems.

Potential extensions include:

- Increasing the maximum parking capacity.
- Utilizing multiple seven-segment digits.
- Incorporating binary-to-BCD conversion.
- Adding configurable occupancy limits.
- Providing parking-full and parking-available indicators.
- Integrating physical proximity sensors.
- Supporting multiple entry and exit lanes.
- Adding sensor timeout logic.
- Incorporating more advanced object classification.
- Developing a compatible self-checking system testbench.
- Transmitting occupancy data through a serial interface.

These are potential extensions and are not claimed as features of the original implementation.

---

## Academic Context

| Category | Information |
|---|---|
| University | Cal Poly Pomona |
| Course | ECE 3300 |
| Laboratory | Lab 08 |
| Topic | Parking Lot Occupancy Counter |
| Platform | Artix-7 FPGA |
| Architecture | Nine-state Moore FSM |
| Counter | Four-bit bounded up/down counter |
| Occupancy range | 0-9 vehicles |
| Academic Result | Full Credit |
| Development | Collaborative laboratory project |

---

## Acknowledgments

Developed collaboratively as part of ECE 3300 coursework at California State Polytechnic University, Pomona.

The original laboratory instructions, supporting counter modules, timer modules, and pushbutton conditioning concepts were provided through the course instructional materials.

The project incorporates finite state machine design, sequential logic, and hardware interfacing concepts developed throughout previous laboratory assignments.

The hardware platform and board-level pin definitions are provided by Digilent, utilizing Xilinx Artix-7 FPGA technology.

All retained academic source files are preserved for engineering portfolio documentation.

---

## Navigation

[Previous Lab: Finite State Machines](../07-Finite-State-Machines/README.md)

[Return to Artix-7 FPGA Digital Design Portfolio](../README.md)
