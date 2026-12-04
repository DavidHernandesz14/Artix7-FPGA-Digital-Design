
# Lab 09 | FPGA Vending Machine Controller

![FPGA](https://img.shields.io/badge/FPGA-Artix--7-blue)
![Board](https://img.shields.io/badge/Board-Nexys_A7--100T-green)
![Language](https://img.shields.io/badge/Language-Verilog_HDL-orange)
![IDE](https://img.shields.io/badge/IDE-Vivado_2022.2-red)
![Architecture](https://img.shields.io/badge/Architecture-FSM-purple)
![Clock](https://img.shields.io/badge/Clock-100_MHz-yellow)

## Overview

This project implements an FPGA-based vending machine controller
using Verilog HDL and the Digilent Nexys A7-100T development board.

The machine accepts nickels, dimes, and quarters to purchase an
item costing 25 cents. A six-state finite state machine manages
coin accumulation, item dispensing, and change calculation.

The system displays the total inserted amount and change due
using a time-multiplexed seven-segment display. Onboard LEDs
indicate the required coin returns and transaction status.

Developed collaboratively as part of ECE 3300 at Cal Poly Pomona.

---

## Technical Specifications

| Parameter | Specification |
|---|---|
| FPGA | Xilinx Artix-7 |
| Device | xc7a100tcsg324-1 |
| Development environment | Vivado 2022.2 |
| Language | Verilog HDL |
| System clock | 100 MHz |
| FSM states | 6 |
| State register | 3 bits |
| Item price | 25 cents |
| Accepted coins | 5, 10, and 25 cents |
| Maximum transaction total | 45 cents |
| Maximum change | 20 cents |
| Total register | 6 bits |
| Change output | 5 bits |
| Active display digits | 4 |
| Reset | Active-low asynchronous |

---

## System Architecture

```mermaid
flowchart TD
    BTN["Coin Pushbuttons"] --> BC["Button Conditioning"]
    BC --> FSM["Vending Machine FSM"]
    FSM --> TOTAL["Total Accumulation"]
    TOTAL --> CHANGE["Change Calculation"]
    FSM --> DISP["Dispense Signal"]
    CHANGE --> LED["Change LEDs"]
    TOTAL --> RGB["RGB Status Driver"]
    TOTAL --> SEG["Seven-Segment Driver"]
    CHANGE --> SEG
    SEG --> OUT["Numerical Display"]
    CLK["100 MHz Clock"] --> FSM
    CLK --> BC
    CLK --> SEG
    RESET["Reset"] --> FSM
```

---

## Finite State Machine

The vending_fsm module uses five payment states and one
dispensing state to manage the transaction.

### State Definitions

| State | Meaning |
|---|---|
| S0 | 0 cents inserted |
| S5 | 5 cents inserted |
| S10 | 10 cents inserted |
| S15 | 15 cents inserted |
| S20 | 20 cents inserted |
| S_VEND | Payment complete |

### State Diagram

```mermaid
stateDiagram-v2
    [*] --> S0
    S0 --> S5: c5
    S0 --> S10: c10
    S0 --> S_VEND: c25

    S5 --> S10: c5
    S5 --> S15: c10
    S5 --> S_VEND: c25

    S10 --> S15: c5
    S10 --> S20: c10
    S10 --> S_VEND: c25

    S15 --> S20: c5
    S15 --> S_VEND: c10 or c25

    S20 --> S_VEND: Any coin

    S_VEND --> S0: item_taken
    S_VEND --> S_VEND: Item not taken
```

Payment states retain their current values when no coin is
inserted. Coin inputs are prioritized in the following order:

**c5 > c10 > c25**

Once the FSM enters S_VEND, additional coin inputs are ignored
until the transaction is completed or reset.

### FSM Interface

| Signal | Function |
|---|---|
| c5 | Nickel input |
| c10 | Dime input |
| c25 | Quarter input |
| item_taken | Transaction completion |
| dispense | Item dispensing indication |
| r5 | Return one nickel |
| r10 | Return one dime |
| r20 | Return two dimes |
| total | Total inserted amount |
| change | Calculated change |

The dispense output is Moore-style because it depends only
on the current FSM state. The change outputs additionally
depend on the stored monetary total.

---

## Monetary Accumulation and Change

A six-bit register stores the total monetary value inserted
during the transaction.

Accepted coin pulses increase the stored total by 5, 10,
or 25 cents.

Once the dispensing state is reached:

$$
Change = Total - 25
$$

The original change-control logic is:

```verilog
assign change = (state_reg == S_VEND) ?
                total_reg - 25 : 0;

assign dispense = (state_reg == S_VEND);

assign r5  = (change == 5 || change == 15);
assign r10 = (change == 10 || change == 15);
assign r20 = (change == 20);
```

### Change Output Table

| Total | Change | r5 | r10 | r20 |
|---|---|---|---|---|
| Below 25 | 0 | 0 | 0 | 0 |
| 25 | 0 | 0 | 0 | 0 |
| 30 | 5 | 1 | 0 | 0 |
| 35 | 10 | 0 | 1 | 0 |
| 40 | 15 | 1 | 1 | 0 |
| 45 | 20 | 0 | 0 | 1 |

The dispense and change signals remain active as applicable
while the FSM remains in S_VEND.

---

## Seven-Segment Display

The seven_seg module displays the monetary total on the
rightmost two digits and the change due on the leftmost
two digits.

Example: 40 cents inserted with 15 cents in change.

```text
 AN7 AN6 AN5 AN4 AN3 AN2 AN1 AN0
  1   5   -   -   -   -   4   0

 Change                  Total
```

The middle four digits are disabled.

Decimal digits are obtained using division and modulo
operations rather than a separate binary-to-BCD converter.

### Display Refresh

An 18-bit refresh counter selects display positions using
count[17:15].

At a 100 MHz system clock:

- Digit selection interval: 327.68 microseconds
- Complete display frame: 2.62144 milliseconds
- Display frame frequency: approximately 381.47 Hz
- Nominal duty cycle per active digit: 12.5%

The display uses active-low segment and anode signals.
The decimal point is disabled.

---

## FPGA Hardware Configuration

### Pushbutton Controls

| Button | FPGA Pin | Function |
|---|---|---|
| BTNR | M17 | Insert nickel |
| BTNC | N17 | Insert dime |
| BTNL | P17 | Insert quarter |
| BTND | P18 | Reset transaction |

### Change Indicators

| LED | FPGA Pin | Function |
|---|---|---|
| LD0 | H17 | Return 5 cents |
| LD1 | K15 | Return 10 cents |
| LD2 | J13 | r20 indicator |
| LD3 | N14 | r20 indicator |

Both LD2 and LD3 are driven by r20 in the retained RTL,
representing the two-dime return.

### RGB Status Indicator

| Inserted Total | Red Duty | Green Duty | Intended Color |
|---|---|---|---|
| 0-10 cents | 256 | 0 | Red |
| 15-20 cents | 256 | 256 | Yellow |
| 25 cents or more | 0 | 256 | Green |

The blue channel is disabled. Actual RGB behavior depends
on the supporting rgb_driver implementation.

### Constraint Summary

| Interface | Configuration |
|---|---|
| Clock | E3, 100 MHz |
| Clock period | 10 ns |
| Pushbuttons | 4 |
| Individual LEDs | 4 |
| RGB outputs | 3 |
| Segment outputs | 7 |
| Anode outputs | 8 |
| Decimal point | 1 |
| Total assigned pins | 28 |
| I/O standard | LVCMOS33 |

All physical pin assignments are included in
vending_constraints.xdc.

---

## Behavioral Simulation

The vending_tb module directly tests vending_fsm using
a 10 ns simulation clock period.

The testbench provides reusable tasks for inserting coins
and asserting item_taken to complete each transaction.

### Testbench Coverage

| Test | Coin Sequence | Total | Expected Change |
|---|---|---|---|
| 1 | 25 | 25 | 0 |
| 2 | 10 + 10 + 5 | 25 | 0 |
| 3 | 10 + 10 + 10 | 30 | 5 |
| 4 | 5 + 25 | 30 | 5 |
| 5 | 10 + 25 | 35 | 10 |
| 6 | 5 + 10 + 25 | 40 | 15 |
| 7 | 10 + 10 + 25 | 45 | 20 |

Each transaction is followed by an item_taken pulse.

The testbench is stimulus-based and intended for waveform
inspection of the total, change, dispense, and return signals.

The table contains expected results derived from the RTL,
rather than newly captured simulation measurements.

---

## Retained Implementation Notes

- The FSM supports item_taken for completing transactions.
- The retained FPGA top-level connects item_taken to zero.
  Consequently, the physical demonstration requires the
  down reset button to begin another transaction.
- The XDC comment describes LD2 as always off, but the actual
  RTL connects both LD2 and LD3 to r20.
- The button and rgb_driver modules are external dependencies
  not included in the retained source collection.
- The original source files and constraints are preserved
  without functional modifications.

---

## Repository Structure

```text
09-Vending-Machine-Controller/
|-- README.md
|-- vending_fsm.v
|-- vending_top.v
|-- seven_seg.v
|-- vending_tb.v
`-- vending_constraints.xdc
```

| File | Description |
|---|---|
| [vending_fsm.v](./vending_fsm.v) | Transaction FSM and change calculation |
| [vending_top.v](./vending_top.v) | Integrated FPGA application |
| [seven_seg.v](./seven_seg.v) | Multiplexed numerical display |
| [vending_tb.v](./vending_tb.v) | FSM simulation testbench |
| [vending_constraints.xdc](./vending_constraints.xdc) | FPGA pin and clock constraints |

---

## Build and Run

### Behavioral Simulation

1. Create an RTL project in Vivado 2022.2.
2. Add vending_fsm.v as a design source.
3. Add vending_tb.v as a simulation source.
4. Set vending_tb as the simulation top.
5. Run Behavioral Simulation.
6. Inspect the transaction and change-return signals.

### FPGA Implementation

1. Select the xc7a100tcsg324-1 FPGA device.
2. Add the retained design sources.
3. Import compatible button and rgb_driver modules.
4. Add vending_constraints.xdc.
5. Set vending_top as the top-level module.
6. Run synthesis and implementation.
7. Generate the bitstream and program the FPGA.
8. Use the pushbuttons to simulate coin insertion.

The complete hardware build requires the external supporting
modules. The FSM testbench can be run independently.

---

## Engineering Skills Demonstrated

- Finite state machine design
- Transaction-based digital control
- Sequential and combinational RTL
- Monetary accumulation and arithmetic
- Change calculation and output decoding
- Pushbutton conditioning
- RGB PWM interface integration
- Time-multiplexed seven-segment displays
- Verilog testbench development
- FPGA hardware interfacing and constraints

---

## Academic Context and Validation

| Category | Information |
|---|---|
| University | Cal Poly Pomona |
| Course | ECE 3300 |
| Laboratory | Lab 09 |
| Topic | Vending Machine Controller |
| Academic Result | Full Credit |
| Development | Collaborative laboratory project |

The original academic implementation is preserved.
Documentation is based on the retained Verilog source files
and laboratory requirements.

No new simulation, synthesis, or hardware verification
has been performed for this portfolio documentation.

## Acknowledgments

Developed collaboratively for ECE 3300 at Cal Poly Pomona.
Supporting instructional materials and starter modules were
provided through the course.

## Navigation

[Previous Lab: Parking Lot Occupancy Counter](../08-Parking-Lot-Occupancy-Counter/README.md)

[Return to Main Repository](../README.md)
