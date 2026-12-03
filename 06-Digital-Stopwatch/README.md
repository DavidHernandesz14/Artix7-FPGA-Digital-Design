
# Lab 06 | FPGA Digital Stopwatch

![FPGA](https://img.shields.io/badge/FPGA-Artix--7-blue)
![Board](https://img.shields.io/badge/Board-Nexys_A7--100T-green)
![Language](https://img.shields.io/badge/Language-Verilog_HDL-orange)
![IDE](https://img.shields.io/badge/IDE-Vivado_2022.2-red)
![Design](https://img.shields.io/badge/Design-Sequential_Logic-purple)
![Clock](https://img.shields.io/badge/Clock-100_MHz-yellow)
![Resolution](https://img.shields.io/badge/Resolution-10_ms-lightgrey)
![Display](https://img.shields.io/badge/Display-MM.SS.FF-darkgreen)

## Overview

This project implements a digital stopwatch using Verilog HDL and the Xilinx Artix-7 FPGA on the Digilent Nexys A7-100T development board.

The stopwatch measures elapsed time with a target resolution of one hundredth of a second and displays minutes, seconds, and fractional seconds using six of the eight onboard seven-segment digits.

The system integrates a parameterized timer, cascaded BCD counters, modulus-6 counters, pushbutton control, and an independently operating time-multiplexed display circuit.

The stopwatch supports start, pause, continue, and reset operations through the physical pushbuttons on the FPGA development board.

The displayed time follows the format:

**MM.SS.FF**

- MM: Minutes, ranging from 00 to 59
- SS: Seconds, ranging from 00 to 59
- FF: Hundredths of a second, ranging from 00 to 99

Developed as part of ECE 3300 at California State Polytechnic University, Pomona.

---

## Objectives

- Develop a clock-driven digital stopwatch.
- Generate timing pulses using a 100 MHz system clock.
- Implement hundredth-of-a-second timing resolution.
- Utilize cascaded BCD counters.
- Implement modulus-6 counting logic.
- Generate carry signals between timing stages.
- Implement start, pause, and continue functionality.
- Utilize active-low reset control.
- Process mechanical pushbutton inputs.
- Develop a time-multiplexed seven-segment display.
- Implement decimal point separators.
- Configure physical FPGA pin assignments.
- Integrate sequential and combinational RTL modules.

---

## Technologies Used

### Software

- Xilinx Vivado 2022.2
- Verilog HDL
- RTL Design
- Xilinx Design Constraints (XDC)
- Vivado Behavioral Simulation
- Vivado Synthesis
- Vivado Implementation
- Vivado Hardware Manager

### Hardware

- Digilent Nexys A7-100T development board
- Xilinx Artix-7 FPGA
- Onboard 100 MHz oscillator
- Eight-digit seven-segment display
- Middle pushbutton
- CPU reset pushbutton
- USB programming interface

---

## Technical Specifications

| Parameter | Specification |
|---|---|
| FPGA family | Xilinx Artix-7 |
| Development board | Nexys A7-100T |
| FPGA device | xc7a100tcsg324-1 |
| Hardware description language | Verilog HDL |
| Development environment | Vivado 2022.2 |
| Logic type | Sequential and combinational |
| System clock | 100 MHz |
| Clock period | 10 ns |
| Timer terminal value | 999999 |
| Target timing pulse frequency | 100 Hz |
| Target time resolution | 0.01 seconds |
| Hundredths range | 00-99 |
| Seconds range | 00-59 |
| Minutes range | 00-59 |
| Display format | MM.SS.FF |
| Active display digits | 6 |
| BCD counter instances | 4 |
| Modulus-6 counters | 2 |
| Display refresh counter | 20 bits |
| Display selection | refresh_counter[18:16] |
| Calculated digit slot duration | 655.36 microseconds |
| Calculated display frame frequency | 190.73 Hz |
| Reset polarity | Active-low |
| Physical FPGA I/O connections | 19 |

---

# System Architecture

## Overall Block Diagram

```mermaid
flowchart TD
    CLK["100 MHz System Clock"] --> TIMER["Timing Pulse Generator"]
    CLK --> BTN["Pushbutton Conditioning"]
    CLK --> REF["Display Refresh Counter"]

    BC["Middle Pushbutton"] --> BTN
    BTN --> RUN["Running-State Register"]
    RUN --> TIMER

    TIMER --> FF["Hundredths Counter: 00-99"]
    FF -->|"Carry"| SS["Seconds Counter: 00-59"]
    SS -->|"Carry"| MM["Minutes Counter: 00-59"]

    FF --> MUX["Display Selection Logic"]
    SS --> MUX
    MM --> MUX

    REF --> MUX

    MUX --> DEC["Seven-Segment Decoder"]
    MUX --> AN["Anode Control"]
    MUX --> DP["Decimal Point Control"]

    DEC --> DISP["Seven-Segment Display"]
    AN --> DISP
    DP --> DISP

    RESET["CPU Reset"] --> TIMER
    RESET --> RUN
    RESET --> FF
    RESET --> SS
    RESET --> MM
```

The architecture separates elapsed-time measurement, user control, and display refresh into distinct functional components.

The display refresh circuit operates independently of the stopwatch running state, allowing the displayed time to remain visible while counting is paused.

---

# Stopwatch Top-Level Module

## Port Configuration

The stopwatch module provides the complete external interface for the FPGA implementation.

```verilog
module stopwatch(
    input clk,
    input btnC,
    input btnCpuReset,
    output [6:0] seg,
    output [7:0] an,
    output dp
);
```

| Signal | Direction | Width | Description |
|---|---|---|---|
| clk | Input | 1 bit | 100 MHz system clock |
| btnC | Input | 1 bit | Start/pause/continue control |
| btnCpuReset | Input | 1 bit | Active-low reset |
| seg | Output | 7 bits | Seven-segment control signals |
| an | Output | 8 bits | Active-low digit enable signals |
| dp | Output | 1 bit | Active-low decimal point |

The stopwatch does not require external slide switches or individual status LEDs.

All displayed information is presented through the onboard seven-segment display.

---

# Timing Pulse Generation

## System Clock

The Nexys A7-100T development board provides a nominal 100 MHz oscillator.

The system clock period is:

$$
T_{clk}=\frac{1}{100,000,000}
$$

$$
T_{clk}=10\text{ ns}
$$

The stopwatch requires a timing event every one hundredth of a second.

$$
T_{tick}=0.01\text{ s}
$$

$$
f_{tick}=\frac{1}{0.01}=100\text{ Hz}
$$

The required number of system clock cycles per timing event is:

$$
N=\frac{100,000,000}{100}
$$

$$
N=1,000,000
$$

For a zero-based timer counting from zero through its terminal value, the required terminal count is:

$$
FINAL\_VALUE=1,000,000-1
$$

$$
FINAL\_VALUE=999999
$$

---

## Parameterized Timer Integration

The original stopwatch implementation instantiates the provided timer_parameter module.

```verilog
wire timer_done;
wire tick_100th = timer_done & running;

timer_parameter #(
    .FINAL_VALUE(999999)
) timer_100th (
    .clk(clk),
    .reset_n(reset_n),
    .enable(running),
    .done(timer_done)
);
```

The terminal count is configured to 999999.

Assuming the supporting timer generates one completion pulse per zero-based counting interval, this configuration produces a timing event every 1,000,000 enabled clock cycles.

The running signal enables the timer.

The timer completion signal is additionally gated by the running state before enabling the hundredths counter.

## Timing Configuration

| Parameter | Value |
|---|---|
| Input clock frequency | 100 MHz |
| Input clock period | 10 ns |
| Terminal count | 999999 |
| Intended cycles per timing event | 1,000,000 |
| Intended timing interval | 10 ms |
| Intended output pulse frequency | 100 Hz |

The timer_parameter implementation is a supporting course module and is not included in the retained source collection.

Its exact terminal-count and pause behavior must be confirmed from the corresponding dependency when reproducing the design.

---

# Hundredths-of-a-Second Counter

## Overview

The hundredths counter represents elapsed fractional seconds from 00 through 99.

Two BCD_counter instances independently maintain the ones and tens digits.

Each counter is intended to operate over the decimal range zero through nine.

## Internal Signals

```verilog
wire [3:0] ff_ones;
wire [3:0] ff_tens;

wire ff_ones_done;
wire ff_tens_done;
```

| Signal | Function |
|---|---|
| ff_ones | Hundredths ones digit |
| ff_tens | Hundredths tens digit |
| ff_ones_done | Ones counter terminal indication |
| ff_tens_done | Tens counter terminal indication |

## Hundredths Ones Counter

```verilog
BCD_counter FF0 (
    .clk(clk),
    .reset_n(reset_n),
    .enable(tick_100th),
    .done(ff_ones_done),
    .Q(ff_ones)
);
```

The first BCD counter advances whenever a hundredth-of-a-second timing pulse is generated.

## Hundredths Tens Counter

```verilog
BCD_counter FF1 (
    .clk(clk),
    .reset_n(reset_n),
    .enable(tick_100th & ff_ones_done),
    .done(ff_tens_done),
    .Q(ff_tens)
);
```

The second BCD counter advances when the hundredths ones digit reaches its terminal count and a timing pulse occurs.

## Hundredths Carry Signal

```verilog
wire ff_done = tick_100th &
               ff_ones_done &
               ff_tens_done;
```

The carry signal is intended to become asserted when the hundredths digits reach 99 and the next timing event occurs.

This event enables the seconds counter.

## Counter Architecture

```mermaid
flowchart LR
    T["100 Hz Tick"] --> A["BCD Counter FF0"]
    A -->|"Terminal Count"| B["BCD Counter FF1"]

    T --> B

    A --> C["Hundredths Ones"]
    B --> D["Hundredths Tens"]

    A --> E["Carry Logic"]
    B --> E
    T --> E

    E --> F["Seconds Enable"]
```

## Expected Counter Progression

| Elapsed Time | Hundredths Digits |
|---|---|
| 0.00 s | 00 |
| 0.01 s | 01 |
| 0.09 s | 09 |
| 0.10 s | 10 |
| 0.50 s | 50 |
| 0.99 s | 99 |
| 1.00 s | 00, with seconds incremented |

---

# Seconds Counter

## Overview

The seconds counter maintains a range of 00 through 59.

The ones digit uses a standard BCD counter.

The tens digit uses custom modulus-6 sequential logic.

This prevents the seconds value from progressing beyond 59.

## Internal Signals

```verilog
wire [3:0] ss_ones;
reg [3:0] ss_tens;

wire ss_ones_done;
```

## Seconds Ones Counter

```verilog
BCD_counter SS0 (
    .clk(clk),
    .reset_n(reset_n),
    .enable(ff_done),
    .done(ss_ones_done),
    .Q(ss_ones)
);
```

The seconds ones digit advances whenever the hundredths counter generates a complete-second carry event.

## Seconds Tens Counter

```verilog
always @(posedge clk or negedge reset_n) begin
    if (!reset_n)
        ss_tens <= 0;
    else if (ff_done && ss_ones_done) begin
        if (ss_tens == 5)
            ss_tens <= 0;
        else
            ss_tens <= ss_tens + 1;
    end
end
```

The seconds tens digit increments when the seconds ones counter reaches its terminal count and the hundredths counter generates a carry.

When the tens digit reaches five, the next valid increment returns it to zero.

The counter utilizes an asynchronous active-low reset.

## Modulus-6 State Progression

```mermaid
flowchart LR
    A["0"] --> B["1"]
    B --> C["2"]
    C --> D["3"]
    D --> E["4"]
    E --> F["5"]
    F --> A
```

## Seconds Carry Signal

```verilog
wire ss_done = ff_done &&
               ss_ones_done &&
               (ss_tens == 5);
```

The carry signal is intended to become asserted at the transition from 59 seconds to zero seconds.

This enables the minutes counter.

---

# Minutes Counter

## Overview

The minutes counter uses the same general architecture as the seconds counter.

The ones digit operates over a decimal range of zero through nine.

The tens digit operates over a range of zero through five.

Together, the two digits represent minutes from 00 through 59.

## Internal Signals

```verilog
wire [3:0] mm_ones;
reg [3:0] mm_tens;

wire mm_ones_done;
```

## Minutes Ones Counter

```verilog
BCD_counter MM0 (
    .clk(clk),
    .reset_n(reset_n),
    .enable(ss_done),
    .done(mm_ones_done),
    .Q(mm_ones)
);
```

The minutes ones digit advances when the seconds counter generates a complete-minute carry event.

## Minutes Tens Counter

```verilog
always @(posedge clk or negedge reset_n) begin
    if (!reset_n)
        mm_tens <= 0;
    else if (ss_done && mm_ones_done) begin
        if (mm_tens == 5)
            mm_tens <= 0;
        else
            mm_tens <= mm_tens + 1;
    end
end
```

The tens digit advances whenever the minutes ones counter reaches its terminal count and a minute carry occurs.

After reaching five, the tens digit returns to zero on its next enabled increment.

---

# Cascaded Counter Architecture

The complete stopwatch utilizes four BCD counter instances and two custom modulus-6 counters.

| Counter | Implementation | Intended Range |
|---|---|---|
| ff_ones | BCD_counter | 0-9 |
| ff_tens | BCD_counter | 0-9 |
| ss_ones | BCD_counter | 0-9 |
| ss_tens | Custom modulus-6 counter | 0-5 |
| mm_ones | BCD_counter | 0-9 |
| mm_tens | Custom modulus-6 counter | 0-5 |

## Counter Hierarchy

```mermaid
flowchart LR
    T["100 Hz Tick"] --> A["FF Ones: Mod-10"]
    A --> B["FF Tens: Mod-10"]
    B --> C["SS Ones: Mod-10"]
    C --> D["SS Tens: Mod-6"]
    D --> E["MM Ones: Mod-10"]
    E --> F["MM Tens: Mod-6"]
```

This diagram represents the logical order of carry propagation.

All sequential timing stages operate using the common system clock rather than using individual counter outputs as separate clocks.

The carry signals serve as clock-enable conditions.

## Expected Rollover Conditions

| Current Time | Next Time |
|---|---|
| 00.00.09 | 00.00.10 |
| 00.00.99 | 00.01.00 |
| 00.09.99 | 00.10.00 |
| 00.59.99 | 01.00.00 |
| 09.59.99 | 10.00.00 |
| 59.59.99 | 00.00.00 |

The intended maximum displayed time is 59 minutes, 59 seconds, and 99 hundredths.

This corresponds to:

$$
59(60)+59+0.99=3599.99\text{ seconds}
$$

The complete timing range contains 360,000 hundredth-of-a-second intervals.

The counters are designed to return to zero after completing the one-hour counting cycle.

---

# Start, Pause, and Continue Control

## Pushbutton Conditioning

Mechanical pushbuttons are asynchronous relative to the FPGA system clock.

The stopwatch instantiates the provided button module to convert a recognized button assertion into a control pulse.

```verilog
wire btn_pressed;
reg running;

button BTN0 (
    .clk(clk),
    .in(btnC),
    .out(btn_pressed)
);
```

The conditioned output is used to toggle the stopwatch running state.

The precise synchronization and debouncing characteristics depend on the supporting button implementation.

## Running-State Register

```verilog
always @(posedge clk or negedge reset_n) begin
    if (!reset_n)
        running <= 1'b0;
    else if (btn_pressed)
        running <= ~running;
end
```

The running register stores whether the stopwatch is enabled or paused.

Each recognized middle-button press toggles the current state.

The active-low reset initializes the stopwatch to its stopped state.

## Running-State Table

| Current State | Button Pulse | Next State |
|---|---|---|
| Stopped | 0 | Stopped |
| Stopped | 1 | Running |
| Running | 0 | Running |
| Running | 1 | Paused |
| Paused | 1 | Running |

Stopped and paused share the same internal running value of zero.

The retained counter values distinguish a paused stopwatch from a freshly reset stopwatch.

## Control State Diagram

```mermaid
stateDiagram-v2
    [*] --> Stopped
    Stopped --> Running: Middle button
    Running --> Stopped: Middle button
    Running --> Stopped: CPU reset
```

The stopped state includes both the initial stopped condition and the paused condition.

The CPU reset also clears the elapsed-time counters.

## Timer Enable Logic

```verilog
wire tick_100th = timer_done & running;
```

When running is zero, timing pulses are prevented from advancing the hundredths counter.

When running is one, valid timer completion events can advance the stopwatch.

Whether the timer preserves its partial hundredth-of-a-second count while paused depends on the implementation of timer_parameter.

The displayed time remains available because the display refresh logic is not gated by running.

---

# Reset Architecture

The CPU reset pushbutton is connected directly to the internal active-low reset signal.

```verilog
wire reset_n = btnCpuReset;
```

When the CPU reset button asserts the active-low reset:

- The running state is cleared.
- The seconds tens digit is cleared.
- The minutes tens digit is cleared.
- Reset is forwarded to the parameterized timer.
- Reset is forwarded to all four BCD counter instances.

The custom running-state and modulus-6 counters use asynchronous active-low reset logic.

The reset characteristics of the supporting timer and BCD counters depend on their individual implementations.

The display refresh counter is initialized separately and is not reset by the CPU reset signal.

The intended post-reset display is:

```text
00.00.00
```

The stopwatch remains stopped until the middle pushbutton is pressed.

---

# Seven-Segment Display Architecture

## Overview

The Nexys A7-100T includes eight seven-segment display digits.

The stopwatch utilizes six digits to represent minutes, seconds, and hundredths.

Rather than relying on a separate complete display-driver module, the retained stopwatch implements its own display scanning and digit-selection logic.

The six digits are refreshed sequentially at a frequency high enough to appear simultaneously illuminated under normal viewing conditions.

---

## Display Format

```text
+----+----+----+----+----+----+----+----+
|    |    | M  | M. | S  | S. | F  | F  |
+----+----+----+----+----+----+----+----+
  AN7  AN6  AN5  AN4  AN3  AN2  AN1  AN0
```

The two unused leftmost digits remain disabled.

Decimal points are enabled on the minutes ones digit and seconds ones digit.

These decimal points act as separators between the three timing fields.

## Physical Digit Organization

| Display Position | Stored Digit | Decimal Point |
|---|---|---|
| AN7 | Disabled | OFF |
| AN6 | Disabled | OFF |
| AN5 | Minutes tens | OFF |
| AN4 | Minutes ones | ON |
| AN3 | Seconds tens | OFF |
| AN2 | Seconds ones | ON |
| AN1 | Hundredths tens | OFF |
| AN0 | Hundredths ones | OFF |

---

# Display Refresh Counter

## Original Verilog Implementation

```verilog
reg [19:0] refresh_counter = 0;

always @(posedge clk)
    refresh_counter <= refresh_counter + 1;
```

The refresh counter continuously advances on the rising edge of the 100 MHz system clock.

It operates independently of the elapsed-time counters.

The counter's initial value is zero.

## Digit Selection

```verilog
wire [2:0] digit_select =
    refresh_counter[18:16];
```

Three bits of the refresh counter determine the currently selected display position.

The selection signal cycles through eight possible states.

Six states activate the stopwatch digits, while the remaining two states disable all digits.

---

## Display Refresh Calculations

Each digit-selection slot lasts:

$$
N_{slot}=2^{16}=65536
$$

system clock cycles.

At a 100 MHz system clock:

$$
T_{slot}=\frac{65536}{100,000,000}
$$

$$
T_{slot}=655.36\text{ microseconds}
$$

The digit-selection frequency is:

$$
f_{slot}=\frac{100,000,000}{65536}
$$

$$
f_{slot}\approx1525.88\text{ Hz}
$$

A complete display frame contains eight selection slots.

$$
T_{frame}=8(655.36\text{ microseconds})
$$

$$
T_{frame}=5.24288\text{ ms}
$$

Therefore:

$$
f_{frame}=\frac{100,000,000}{2^{19}}
$$

$$
f_{frame}\approx190.73\text{ Hz}
$$

## Refresh Performance

| Parameter | Calculated Value |
|---|---|
| System clock | 100 MHz |
| Clock cycles per selection slot | 65,536 |
| Digit slot duration | 655.36 microseconds |
| Digit-selection frequency | 1,525.88 Hz |
| Selection slots per frame | 8 |
| Complete frame duration | 5.24288 ms |
| Complete frame frequency | 190.73 Hz |
| Nominal duty cycle per enabled digit | 12.5% |

The calculated refresh frequency allows the six enabled digits to appear continuously illuminated through time multiplexing.

Each individual digit is physically active during only its assigned selection slot.

These values are derived from the original refresh counter implementation rather than measured timing results.

---

# Active-Low Display Control

The Nexys A7 seven-segment display utilizes active-low segment and anode control signals.

A logic zero activates the corresponding display output.

The stopwatch initializes its combinational display-control outputs as follows:

```verilog
an_reg = 8'b11111111;
display_digit = 4'd0;
dp_reg = 1'b1;
```

This default configuration disables all display digits and turns off the decimal point.

## Original Display Selection Logic

```verilog
always @(*) begin
    an_reg = 8'b11111111;
    display_digit = 4'd0;
    dp_reg = 1'b1;

    case (digit_select)
        3'd0: begin
            an_reg = 8'b11111110;
            display_digit = ff_ones;
        end

        3'd1: begin
            an_reg = 8'b11111101;
            display_digit = ff_tens;
        end

        3'd2: begin
            an_reg = 8'b11111011;
            display_digit = ss_ones;
            dp_reg = 1'b0;
        end

        3'd3: begin
            an_reg = 8'b11110111;
            display_digit = ss_tens;
        end

        3'd4: begin
            an_reg = 8'b11101111;
            display_digit = mm_ones;
            dp_reg = 1'b0;
        end

        3'd5: begin
            an_reg = 8'b11011111;
            display_digit = mm_tens;
        end

        default: begin
            an_reg = 8'b11111111;
            dp_reg = 1'b1;
        end
    endcase
end
```

The case statement selects the numerical value, active display digit, and decimal point status.

All combinational outputs receive default values before the case statement is evaluated.

## Display Selection Table

| digit_select | an[7:0] | Selected Digit | dp |
|---|---|---|---|
| 000 | 11111110 | Hundredths ones | 1 |
| 001 | 11111101 | Hundredths tens | 1 |
| 010 | 11111011 | Seconds ones | 0 |
| 011 | 11110111 | Seconds tens | 1 |
| 100 | 11101111 | Minutes ones | 0 |
| 101 | 11011111 | Minutes tens | 1 |
| 110 | 11111111 | Disabled | 1 |
| 111 | 11111111 | Disabled | 1 |

Only one anode is enabled during each active digit-selection state.

The decimal point is active-low and is illuminated only during the selected separator positions.

---

# Decimal-to-Seven-Segment Decoder

## Overview

The sseg_decoder module converts a four-bit decimal digit into the corresponding seven-segment control pattern.

Unlike a hexadecimal decoder supporting values zero through F, the retained decoder supports decimal digits zero through nine.

Input values outside the valid decimal range produce a blank segment pattern.

## Port Configuration

| Signal | Direction | Width | Description |
|---|---|---|
| digit | Input | 4 bits | Numerical digit |
| seg | Output | 7 bits | Active-low segment controls |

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

## Original Verilog Implementation

```verilog
module sseg_decoder(
    input [3:0] digit,
    output reg [6:0] seg
);

always @(*) begin
    case (digit)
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

endmodule
```

The module uses behavioral combinational modeling with a case statement.

The default condition disables all seven segments.

## Decimal Encoding Table

| Decimal Digit | Binary Input | Active-Low Segment Pattern |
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

## Decoder Integration

The selected numerical digit is connected directly to the decoder.

```verilog
sseg_decoder DISPLAY (
    .digit(display_digit),
    .seg(seg)
);
```

The anode and decimal point outputs are connected through continuous assignments.

```verilog
assign an = an_reg;
assign dp = dp_reg;
```

---

# Display Multiplexing Block Diagram

```mermaid
flowchart TD
    CLK["100 MHz Clock"] --> REF["20-bit Refresh Counter"]
    REF --> SEL["Bits 18:16"]

    SEL --> MUX["Digit Selection Logic"]

    FF0["Hundredths Ones"] --> MUX
    FF1["Hundredths Tens"] --> MUX
    SS0["Seconds Ones"] --> MUX
    SS1["Seconds Tens"] --> MUX
    MM0["Minutes Ones"] --> MUX
    MM1["Minutes Tens"] --> MUX

    MUX -->|"4-bit Digit"| DEC["Seven-Segment Decoder"]
    MUX -->|"8-bit Anode Pattern"| AN["Digit Enables"]
    MUX -->|"Decimal Point"| DP["Separator Control"]

    DEC --> DISP["MM.SS.FF Display"]
    AN --> DISP
    DP --> DISP
```

The independent display refresh architecture maintains a visible display even when elapsed-time measurement is paused.

---

# FPGA Hardware Implementation

## Board Controls

| Board Component | Verilog Signal | Function |
|---|---|---|
| 100 MHz oscillator | clk | System clock |
| BTNC | btnC | Start, pause, and continue |
| CPU RESET | btnCpuReset | Reset stopwatch |
| CA-CG | seg[6:0] | Seven-segment controls |
| AN0-AN7 | an[7:0] | Display digit selection |
| DP | dp | Decimal point separators |

No slide switches are required for normal stopwatch operation.

---

# FPGA Pin Constraints

The original stopwatch_constraints.xdc file defines the system clock, physical pushbutton connections, seven-segment outputs, decimal point, and anode selection pins.

All assigned interfaces utilize the LVCMOS33 electrical standard.

## Clock Configuration

```tcl
set_property PACKAGE_PIN E3 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]

create_clock -period 10.000 -name sys_clk [get_ports clk]
```

The clock constraint specifies a 10 ns period corresponding to the 100 MHz oscillator.

## Clock and Pushbutton Assignments

| Board Component | Verilog Port | Package Pin | I/O Standard |
|---|---|---|---|
| 100 MHz clock | clk | E3 | LVCMOS33 |
| Middle pushbutton | btnC | N17 | LVCMOS33 |
| CPU RESET | btnCpuReset | C12 | LVCMOS33 |

## Pushbutton Constraints

```tcl
set_property PACKAGE_PIN N17 [get_ports btnC]
set_property IOSTANDARD LVCMOS33 [get_ports btnC]

set_property PACKAGE_PIN C12 [get_ports btnCpuReset]
set_property IOSTANDARD LVCMOS33 [get_ports btnCpuReset]
```

The CPU reset input is active-low.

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
| DP | dp | H15 | LVCMOS33 |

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

Although AN6 and AN7 are not illuminated during normal operation, their physical outputs remain constrained so the stopwatch can actively disable these digits.

## Physical I/O Summary

| Interface | Number of Pins |
|---|---|
| System clock | 1 |
| Pushbuttons | 2 |
| Segment controls | 7 |
| Decimal point | 1 |
| Anode controls | 8 |
| Total | 19 |

The original XDC file is preserved without modifications.

---

# Expected Hardware Demonstrations

## Test 1: CPU Reset

Press the CPU reset pushbutton.

Expected display:

```text
00.00.00
```

The stopwatch should remain stopped.

## Test 2: Start

Press the middle pushbutton.

The running-state register toggles from zero to one.

The stopwatch begins advancing in hundredth-of-a-second intervals.

Example progression:

```text
00.00.00
00.00.01
00.00.02
00.00.03
...
```

## Test 3: Hundredths Rollover

Allow the stopwatch to continue counting.

Expected transition:

```text
00.00.98
00.00.99
00.01.00
00.01.01
```

The hundredths digits return to zero and the seconds counter increments.

## Test 4: Pause

Press the middle pushbutton while the stopwatch is running.

The elapsed-time counters should retain their current values.

Example paused display:

```text
00.12.34
```

The display refresh circuit continues operating while the stopwatch is paused.

## Test 5: Continue

Press the middle pushbutton again.

The stopwatch resumes counting from the retained displayed time rather than restarting from zero.

Example progression:

```text
00.12.34
00.12.35
00.12.36
```

## Test 6: Minutes Rollover

Allow the stopwatch to approach one minute.

Expected transition:

```text
00.59.98
00.59.99
01.00.00
01.00.01
```

The seconds and hundredths counters return to zero while the minutes counter increments.

## Test 7: Reset While Running

Press the CPU reset button while the stopwatch is active.

Expected display:

```text
00.00.00
```

The running-state register should return to zero.

## Test 8: Maximum Time Rollover

The intended maximum-time transition is:

```text
59.59.98
59.59.99
00.00.00
00.00.01
```

This demonstrates the complete one-hour counting cycle.

---

## Functional Verification Summary

| Test | Action | Expected Result |
|---|---|---|
| Reset | Press CPU RESET | Time clears to 00.00.00 |
| Start | Press BTNC | Stopwatch begins counting |
| Timing resolution | Allow counting | Hundredths advance every nominal 10 ms |
| Hundredths carry | Reach FF = 99 | Seconds increment |
| Seconds carry | Reach SS = 59 and FF = 99 | Minutes increment |
| Pause | Press BTNC while running | Displayed time holds |
| Continue | Press BTNC while paused | Counting resumes |
| Display refresh | Observe six digits | Digits appear continuously visible |
| Decimal separators | Observe displayed time | MM.SS.FF format |
| Unused digits | Observe AN6 and AN7 | Both remain disabled |
| Reset while running | Press CPU RESET | Time clears and counting stops |
| Maximum rollover | Reach 59.59.99 | Time returns to 00.00.00 |

These tests describe expected behavior based on the original RTL and laboratory requirements.

The expected timing behavior assumes compatible implementations of the supporting timer and BCD counter modules.

---

# Hierarchical Module Organization

```mermaid
flowchart TD
    A["stopwatch"] --> B["timer_parameter"]
    A --> C["button"]
    A --> D["BCD_counter FF0"]
    A --> E["BCD_counter FF1"]
    A --> F["BCD_counter SS0"]
    A --> G["BCD_counter MM0"]
    A --> H["Seconds Modulus-6 Logic"]
    A --> I["Minutes Modulus-6 Logic"]
    A --> J["Running-State Register"]
    A --> K["Display Refresh Counter"]
    A --> L["Display Selection Logic"]
    A --> M["sseg_decoder"]
```

The architecture demonstrates modular integration of reusable timing components and custom sequential logic.

## Module Summary

| Module or Logic Block | Function |
|---|---|
| stopwatch | Complete integrated stopwatch system |
| timer_parameter | Timing pulse generation |
| BCD_counter | Decimal digit counting |
| button | Pushbutton pulse generation |
| sseg_decoder | Decimal segment encoding |
| Running-state register | Start/pause/continue control |
| Seconds tens logic | Modulus-6 seconds counting |
| Minutes tens logic | Modulus-6 minutes counting |
| Refresh counter | Continuous display scanning |
| Display selection logic | Digit, anode, and decimal point selection |

---

# Repository Structure

```text
06-Digital-Stopwatch/
|
|-- README.md
|-- stopwatch.v
|-- sseg_decoder.v
`-- stopwatch_constraints.xdc
```

## Source Code and Constraints

| File | Description |
|---|---|
| [stopwatch.v](./stopwatch.v) | Integrated stopwatch RTL, counter logic, control, and display multiplexing |
| [sseg_decoder.v](./sseg_decoder.v) | Decimal-to-seven-segment decoder |
| [stopwatch_constraints.xdc](./stopwatch_constraints.xdc) | System clock and physical FPGA pin assignments |

All three available original academic files are preserved without modifications.

## Supporting Dependencies

| Module | Purpose | Required Instances |
|---|---|---|
| timer_parameter | Hundredth-of-a-second timing pulse generation | 1 |
| BCD_counter | Decimal digit counting | 4 |
| button | Pushbutton conditioning and pulse generation | 1 |

The stopwatch references reusable supporting modules introduced through the course's starter code and previous laboratory assignments.

These modules are not included in the retained Lab 06 source collection.

Compatible versions must be supplied when reproducing the complete Vivado implementation.

---

# Build and Run

## Requirements

- Xilinx Vivado 2022.2
- Digilent Nexys A7-100T development board
- USB programming cable
- Included Verilog source files
- Included XDC constraint file
- Compatible timer_parameter module
- Compatible BCD_counter module
- Compatible button module

## Vivado Project Configuration

1. Open Xilinx Vivado.
2. Create a new RTL project.
3. Select xc7a100tcsg324-1 as the target FPGA device.
4. Add stopwatch.v as a design source.
5. Add sseg_decoder.v as a design source.
6. Import the required timer_parameter, BCD_counter, and button modules.
7. Add stopwatch_constraints.xdc as a constraint file.
8. Set stopwatch as the top-level design module.
9. Confirm that all module dependencies resolve.
10. Run synthesis.
11. Run implementation.
12. Generate the bitstream.

## FPGA Programming

1. Connect the Nexys A7-100T development board.
2. Open Vivado Hardware Manager.
3. Select Auto Connect.
4. Program the FPGA using the generated bitstream.
5. Press the CPU reset button.
6. Press the middle pushbutton to start timing.
7. Press the middle pushbutton again to pause.
8. Press it again to continue.
9. Verify hundredths, seconds, and minutes rollover.

The original source collection requires the supporting module dependencies before a complete standalone Vivado build can be reproduced.

---

# Functional Validation

The original laboratory assignment received full academic credit.

The retained source files document the stopwatch's integrated RTL implementation and physical FPGA configuration.

Static source review covers:

- Parameterized timer configuration
- Hundredth-of-a-second timing calculations
- Cascaded BCD counter integration
- Modulus-6 seconds counting
- Modulus-6 minutes counting
- Carry propagation between timing fields
- Running-state control
- Active-low reset handling
- Pushbutton module integration
- Independent display refresh
- Combinational display selection
- Decimal segment encoding
- Decimal point separators
- Physical FPGA pin assignments
- System clock constraints

The display refresh frequency and expected timing intervals are calculated from the original RTL configuration.

The original simulation testbenches, captured waveforms, and utilization reports are not included in the retained source collection.

No new Vivado behavioral simulation, synthesis, timing analysis, or physical FPGA verification has been performed for this portfolio.

All available academic source and constraint files are preserved without functional modifications.

---

# Engineering Skills Demonstrated

## Sequential Digital Logic

- Clock-driven storage
- State retention
- Counter architecture
- Cascaded counter design
- Modulus-10 counting
- Modulus-6 counting
- Clock-enable control
- Asynchronous active-low reset
- Running-state registers

## Digital Timing Systems

- Clock frequency calculations
- Timing interval calculations
- Terminal-count configuration
- Timer-controlled counters
- Hundredth-of-a-second timing
- Carry propagation
- Time rollover
- Elapsed-time measurement

## Verilog HDL

- Structural modeling
- Behavioral modeling
- Sequential always blocks
- Combinational always blocks
- Nonblocking assignments
- Case statements
- Module parameterization
- Named port connections
- Continuous assignments
- Multi-bit signal buses
- Hierarchical RTL integration

## Display Engineering

- Seven-segment display encoding
- Time-multiplexed display architecture
- Active-low anode selection
- Display refresh frequency analysis
- Duty-cycle calculations
- Decimal point control
- Multi-digit numerical representation
- Independent display and timing logic

## FPGA Development

- System clock configuration
- Physical pushbutton interfacing
- XDC constraint development
- Package pin mapping
- Electrical I/O standards
- RTL synthesis workflow
- FPGA implementation
- Hardware programming
- Functional verification methodology

---

# Relationship to Previous Laboratories

```mermaid
flowchart LR
    A["Lab 00: Multiplexers"] --> B["Lab 01: Arithmetic"]
    B --> C["Lab 02: Binary-to-BCD"]
    C --> D["Lab 03: Display Building Blocks"]
    D --> E["Lab 04: Registers"]
    E --> F["Lab 05: Multiplexed Displays"]
    F --> G["Lab 06: Digital Stopwatch"]
```

Lab 00 introduced hierarchical combinational hardware design.

Lab 01 introduced reusable arithmetic circuits.

Lab 02 introduced decimal numerical representation.

Lab 03 introduced seven-segment encoding and digit selection.

Lab 04 introduced sequential storage and pushbutton control.

Lab 05 introduced automatic time-multiplexed display concepts.

Lab 06 integrates these concepts into a functional digital timing system.

The stopwatch demonstrates the transition from individual digital building blocks to a complete FPGA-based application.

---

## Applications

The concepts demonstrated in this laboratory are relevant to:

- Digital stopwatches
- Digital clocks
- Countdown timers
- Industrial timing systems
- Sports timing systems
- Embedded instrumentation
- FPGA-based control systems
- Digital measurement equipment
- Frequency counters
- Human-readable numerical interfaces

---

## Academic Context

| Category | Information |
|---|---|
| University | Cal Poly Pomona |
| Course | ECE 3300 |
| Laboratory | Lab 06 |
| Topic | Stopwatch |
| Platform | Artix-7 FPGA |
| Display Format | MM.SS.FF |
| Target Time Resolution | 0.01 seconds |
| Academic Result | Full Credit |
| Development | Collaborative laboratory project |

## Acknowledgments

Developed collaboratively as part of ECE 3300 coursework at California State Polytechnic University, Pomona.

The original laboratory instructions and supporting timing, counter, and pushbutton modules were provided through the course's instructional materials.

The hardware platform and board-level pin definitions are provided by Digilent, utilizing Xilinx Artix-7 FPGA technology.

Original academic implementations are preserved for engineering portfolio documentation.

---

## Navigation

[Return to Artix-7 FPGA Digital Design Portfolio](../README.md)
