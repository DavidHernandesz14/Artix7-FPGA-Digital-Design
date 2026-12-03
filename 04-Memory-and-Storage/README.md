
# Lab 04 | Register File and Accumulator

![FPGA](https://img.shields.io/badge/FPGA-Artix--7-blue)
![Board](https://img.shields.io/badge/Board-Nexys_A7--100T-green)
![Language](https://img.shields.io/badge/Language-Verilog_HDL-orange)
![IDE](https://img.shields.io/badge/IDE-Vivado_2022.2-red)
![Design](https://img.shields.io/badge/Design-Sequential_Logic-purple)
![Memory](https://img.shields.io/badge/Memory-512_Bits-yellow)
![Clock](https://img.shields.io/badge/Clock-100_MHz-lightgrey)

## Overview

This project demonstrates sequential digital circuit design using Verilog HDL and the Xilinx Artix-7 FPGA on the Digilent Nexys A7-100T development board.

The laboratory transitions from combinational logic to clock-driven storage elements, introducing registers, register files, pushbutton conditioning, tri-state buffers, and arithmetic feedback.

The project consists of two primary hardware implementations:

1. A parameterized register file configured to store 128 four-bit values.
2. A four-bit arithmetic accumulator supporting addition and subtraction.

Both applications utilize the onboard seven-segment display to present stored hexadecimal values.

The project also incorporates a pushbutton conditioning module to generate single-clock-cycle control pulses for register loading.

Developed as part of ECE 3300 at California State Polytechnic University, Pomona.

---

## Objectives

- Understand sequential digital circuit design.
- Implement load-enabled registers.
- Develop parameterized register file architectures.
- Utilize independent read and write ports.
- Implement address decoding using binary decoders.
- Understand tri-state buffers and high-impedance signals.
- Generate single-cycle pushbutton control pulses.
- Understand synchronization and mechanical switch bouncing.
- Implement arithmetic feedback circuits.
- Develop a four-bit accumulator.
- Utilize active-low reset signals.
- Interface stored data with seven-segment displays.
- Configure FPGA clock and physical pin constraints.
- Analyze theoretical FPGA storage requirements.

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
- Onboard 100 MHz oscillator
- Slide switches
- Mechanical pushbuttons
- CPU reset button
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
| Logic type | Sequential and combinational |
| System clock | 100 MHz |
| Clock period | 10 ns |
| Register file depth | 128 registers |
| Register width | 4 bits |
| Total register file storage | 512 bits |
| Address width | 7 bits |
| Read ports | 1 |
| Write ports | 1 |
| Accumulator width | 4 bits |
| Accumulator operations | Addition and subtraction |
| Pushbutton shift register | 3 bits |
| Display representation | Hexadecimal |
| Accumulator reset | Synchronous, active-low |

---

## Project Architecture

```mermaid
flowchart TD
    A["Lab 04: Sequential Logic"] --> B["Part 1: Register File"]
    A --> C["Part 2: Accumulator"]

    B --> D["128 x 4-bit Register Array"]
    B --> E["Read and Write Address Decoders"]
    B --> F["Tri-State Read Bus"]

    C --> G["4-bit Register"]
    C --> H["Adder/Subtractor"]
    C --> I["Arithmetic Feedback"]

    B --> J["Pushbutton Conditioning"]
    C --> J

    B --> K["Hexadecimal Display"]
    C --> K
```

Both applications reuse common register, pushbutton, and hexadecimal display modules.

---

# Preliminary Circuit | Pushbutton Conditioning

## Overview

Mechanical pushbuttons introduce timing and signal integrity considerations when connected to synchronous digital circuits.

The laboratory introduces three important concepts:

### Synchronization

Pushbuttons are asynchronous inputs because their transitions are not aligned with the FPGA system clock.

Sampling an asynchronous input using clocked storage elements helps reduce the risk of metastability propagating into the remaining digital circuit.

### Debouncing

Mechanical contacts may produce multiple transitions before settling into a stable state.

A debouncing circuit is intended to prevent these transitions from being interpreted as separate button presses.

### Edge Detection

A pushbutton may remain asserted for thousands or millions of clock cycles.

An edge-detection circuit converts the recognized button assertion into a short control pulse.

This allows a register to load once per recognized button press rather than repeatedly loading while the button remains pressed.

---

## Button Module

The retained button.v module implements a clocked shift register and output pattern detector.

### Port Configuration

| Signal | Direction | Width | Description |
|---|---|---|---|
| clk | Input | 1 bit | System clock |
| in | Input | 1 bit | Raw pushbutton input |
| out | Output | 1 bit | Single-cycle control pulse |

### Original Verilog Logic

```verilog
localparam N = 3;

reg [N - 1:0] Q_reg, Q_next;

always @(posedge clk)
begin
    Q_reg <= Q_next;
end

always @(Q_reg, in)
begin
    Q_next = {in, Q_reg[N - 1:1]};
end

assign out = (&Q_reg[N - 1:1]) & ~Q_reg[0];
```

The pushbutton input is sampled into the most significant bit of the shift register.

Previously sampled values shift toward the least significant bit on each rising clock edge.

The output is asserted when the shift register contains the pattern 110.

---

## Expected Pulse Generation

Assuming the sampled button history initially contains three zeros:

| Clock Event | Button Input | Shift Register | Output |
|---|---|---|---|
| Initial stable state | 0 | 000 | 0 |
| First rising edge | 1 | 100 | 0 |
| Second rising edge | 1 | 110 | 1 |
| Third rising edge | 1 | 111 | 0 |
| Button held | 1 | 111 | 0 |
| First release sample | 0 | 011 | 0 |
| Second release sample | 0 | 001 | 0 |
| Third release sample | 0 | 000 | 0 |

The output pulse remains asserted for one system clock period when the expected transition pattern is detected.

At a 100 MHz clock frequency:

$$
T=\frac{1}{100,000,000}=10\text{ ns}
$$

The nominal output pulse width is therefore 10 ns.

### Button Conditioning Architecture

```mermaid
flowchart LR
    A["Raw Pushbutton"] --> B["3-bit Shift Register"]
    C["100 MHz Clock"] --> B
    B --> D["Pattern Detector: 110"]
    D --> E["Single-Cycle Enable Pulse"]
```

The retained three-sample implementation demonstrates synchronization and pulse generation.

Its short sampling window should not be interpreted as a guaranteed millisecond-scale mechanical debounce filter. Longer filtering intervals may be necessary in applications requiring more robust mechanical switch debouncing.

The original implementation is preserved unchanged.

---

# Load-Enabled Register

## Overview

The simple_register_load module provides the fundamental storage element used throughout this laboratory.

The register stores an N-bit value and updates its contents on a rising clock edge.

The parameter N determines the number of stored bits.

## Port Configuration

| Signal | Direction | Width | Description |
|---|---|---|---|
| clk | Input | 1 bit | System clock |
| load | Input | 1 bit | Register load enable |
| reset_n | Input | 1 bit | Active-low synchronous reset |
| I | Input | N bits | New input data |
| Q | Output | N bits | Stored register value |

## Original Register Architecture

```verilog
reg [N - 1:0] Q_reg, Q_next;

always @(posedge clk)
begin
    if(!reset_n)
        Q_reg <= 0;
    else
        Q_reg <= Q_next;
end
```

The clocked always block describes the storage elements.

The register's reset has priority over the next-state value.

## Next-State Logic

```verilog
always @(load, I, Q_reg)
begin
    if (load)
        Q_next = I;
    else
        Q_next = Q_reg;
end
```

When load is asserted, the next-state value is obtained from the input data.

Otherwise, the current register value is retained.

## Output Logic

```verilog
assign Q = Q_reg;
```

The output continuously represents the currently stored register value.

## Register Operation Table

| reset_n | load | Rising Clock Edge | Next Register Value |
|---|---|---|---|
| 0 | X | Yes | Zero |
| 1 | 0 | Yes | Previous value |
| 1 | 1 | Yes | Input I |
| X | X | No | Previous value |

The reset is synchronous because it is evaluated within the rising-edge clocked block.

---

## Register Block Diagram

```mermaid
flowchart LR
    I["Input I"] --> MUX["Load MUX"]
    LOAD["Load Enable"] --> MUX
    MUX --> REG["N-bit Register"]
    REG -->|"Feedback"| MUX

    CLK["Clock"] --> REG
    RST["reset_n"] --> REG

    REG --> Q["Stored Output Q"]
```

The feedback connection allows the register to retain its previous value when loading is disabled.

---

# Part 1 | Parameterized Register File

## Overview

A register file is an organized collection of storage registers that allows digital systems to access data using addresses.

Register files are widely used in processor architectures to store operands, intermediate results, and working data.

This laboratory implements a register file using individual load-enabled registers rather than explicitly instantiated dedicated RAM blocks.

The design provides independent read and write interfaces.

## Register File Parameters

```verilog
parameter N = 3,
parameter BITS = 4
```

| Parameter | Description |
|---|---|
| N | Number of address bits |
| BITS | Number of bits stored in each register |

The number of registers is determined by:

$$
\text{Register Count}=2^N
$$

The total storage capacity is:

$$
\text{Storage Capacity}=2^N \times BITS
$$

### Configured Laboratory Implementation

The final register file application uses:

```verilog
.N(7),
.BITS(4)
```

Therefore:

$$
2^7=128\text{ registers}
$$

$$
128 \times 4=512\text{ bits}
$$

---

## Register File Interface

| Signal | Direction | Width | Description |
|---|---|---|---|
| clk | Input | 1 bit | System clock |
| WE | Input | 1 bit | Write enable |
| address_w | Input | N bits | Write address |
| address_r | Input | N bits | Read address |
| data_w | Input | BITS bits | Data to be written |
| data_r | Output | BITS bits | Selected stored data |

The write interface determines which register receives new data.

The read interface selects which stored value appears on the output bus.

The write operation is synchronous, while the read selection is combinational.

---

## Register File Architecture

```mermaid
flowchart LR
    AW["Write Address"] --> WD["Write Decoder"]
    WE["Write Enable"] --> WD

    WD --> R0["Register 0"]
    WD --> R1["Register 1"]
    WD --> RN["Register 127"]

    DW["Write Data"] --> R0
    DW --> R1
    DW --> RN

    CLK["Clock"] --> R0
    CLK --> R1
    CLK --> RN

    AR["Read Address"] --> RD["Read Decoder"]

    R0 --> T0["Tri-State Buffer 0"]
    R1 --> T1["Tri-State Buffer 1"]
    RN --> TN["Tri-State Buffer 127"]

    RD --> T0
    RD --> T1
    RD --> TN

    T0 --> BUS["Shared Read Bus"]
    T1 --> BUS
    TN --> BUS

    BUS --> DR["Read Data"]
```

The diagram shows representative registers from the complete 128-register implementation.

---

## Address Decoding

The register file uses two instances of decoder_generic.

Each decoder converts an N-bit address into a one-hot output containing 2^N signals.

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

When enabled, the output corresponding to the selected address is asserted.

The remaining outputs are deasserted.

### Write Address Decoder

```verilog
decoder_generic #(.N(N)) write_decoder (
    .w(address_w),
    .en(WE),
    .y(write_select)
);
```

The write decoder is enabled only when WE is asserted.

This ensures that the selected register receives its load-enable signal during a write operation.

### Read Address Decoder

```verilog
decoder_generic #(.N(N)) read_decoder (
    .w(address_r),
    .en(1'b1),
    .y(read_select)
);
```

The read decoder remains permanently enabled.

It selects the register associated with the current read address.

---

## Internal Signal Organization

```verilog
wire [0:(2**N)-1] write_select;
wire [0:(2**N)-1] read_select;
wire [BITS-1:0] reg_out [0:(2**N)-1];
```

| Signal | Configured Size | Function |
|---|---|---|
| write_select | 128 bits | Individual register load enables |
| read_select | 128 bits | Individual read selection signals |
| reg_out | 128 x 4 bits | Stored register outputs |

The ascending decoder output indices correspond directly to the generated register indices.

---

## Register Array Generation

The original implementation uses a Verilog generate loop to instantiate the required number of registers.

```verilog
genvar i;

generate
    for (i = 0; i < 2**N; i = i + 1) begin

        simple_register_load #(.N(BITS)) reg_inst (
            .clk(clk),
            .load(write_select[i]),
            .I(data_w),
            .Q(reg_out[i])
        );

        assign data_r = read_select[i]
            ? reg_out[i]
            : {BITS{1'bz}};

    end
endgenerate
```

The generate loop creates repeated hardware structures during elaboration.

It is not a software loop executed during FPGA operation.

For N = 7, the loop instantiates 128 individual register modules.

Each register stores four bits.

All registers receive the common write-data bus, but only the selected register receives an asserted load signal.

---

# Tri-State Buffer Architecture

## Overview

A tri-state buffer allows a digital output to represent three logical conditions:

- Logic zero
- Logic one
- High impedance

The high-impedance state is represented using the Verilog value Z.

A high-impedance driver does not actively drive the shared output bus.

## Original Tri-State Implementation

```verilog
assign data_r = read_select[i]
    ? reg_out[i]
    : {BITS{1'bz}};
```

When read_select[i] is asserted, the corresponding register drives the shared read-data bus.

When read_select[i] is deasserted, the corresponding register contributes a high-impedance value.

For four-bit registers:

```text
Enabled:   data_r = reg_out[i]
Disabled:  data_r = zzzz
```

## Tri-State Truth Table

| Enable | Input A | Output B |
|---|---|---|
| 0 | 0 | Z |
| 0 | 1 | Z |
| 1 | 0 | 0 |
| 1 | 1 | 1 |

## Shared Read Bus

```mermaid
flowchart LR
    A["Register 0"] --> T0["Tri-State Buffer"]
    B["Register 1"] --> T1["Tri-State Buffer"]
    C["Register 127"] --> T2["Tri-State Buffer"]

    S0["read_select[0]"] --> T0
    S1["read_select[1]"] --> T1
    S2["read_select[127]"] --> T2

    T0 --> BUS["Shared 4-bit Bus"]
    T1 --> BUS
    T2 --> BUS

    BUS --> OUT["data_r"]
```

The one-hot read decoder ensures that only one register is selected to drive the read bus.

Internal tri-state descriptions on modern FPGAs are generally synthesized into equivalent selection logic rather than physical internal tri-state buffers.

The final hardware mapping depends on Vivado synthesis and optimization.

---

# Register File Application

## Overview

The reg_file_application module integrates the parameterized register file with the physical switches, pushbutton conditioning circuit, and hexadecimal display.

## Top-Level Interface

| Signal | Direction | Width | Description |
|---|---|---|---|
| clk | Input | 1 bit | System clock |
| sw | Input | 16 bits | Board switches |
| btnD | Input | 1 bit | Down pushbutton |
| sseg | Output | 7 bits | Segment controls |
| an | Output | 8 bits | Active-low digit selection |
| dp | Output | 1 bit | Decimal point control |

## Write Enable Generation

```verilog
wire WE;

button btn_down (
    .clk(clk),
    .in(btnD),
    .out(WE)
);
```

The down pushbutton is processed by the button conditioning module.

Its output provides the register file write-enable signal.

---

## Shared Address Switches

The Nexys A7-100T does not provide enough slide switches to assign independent physical switches to both seven-bit addresses.

The design therefore shares SW4 through SW10 between the read and write addresses.

SW15 determines which address receives the switch value.

### Original Address Selection Logic

```verilog
assign address_w = (sw[15] == 1'b0)
    ? sw[10:4]
    : 7'b0;

assign address_r = (sw[15] == 1'b1)
    ? sw[10:4]
    : 7'b0;
```

### Address Selection Table

| SW15 | Operating Mode | Write Address | Read Address |
|---|---|---|---|
| 0 | Write address selection | SW10-SW4 | 0 |
| 1 | Read address selection | 0 | SW10-SW4 |

The unused address is forced to zero rather than retaining its previous address.

The underlying register file supports separate read and write addresses, while the physical demonstration shares one address-switch group.

The write-enable signal is not gated by SW15 in the retained implementation.

Consequently, pressing the down button in read-address mode can write data to address zero.

---

## Register File Instantiation

```verilog
reg_file #(
    .N(7),
    .BITS(4)
) RF (
    .clk(clk),
    .WE(WE),
    .address_w(address_w),
    .address_r(address_r),
    .data_w(sw[3:0]),
    .data_r(data_r)
);
```

The application configures a 128-word register file containing four bits per word.

SW0 through SW3 provide the data to be stored.

---

## Seven-Segment Display Integration

```verilog
hex2sseg H0 (
    .hex(data_r),
    .sseg(sseg)
);

assign an = 8'b11111110;
assign dp = 1'b1;
```

The selected register value is converted into an active-low hexadecimal segment pattern.

Only digit zero is enabled.

The decimal point is disabled.

Stored values ranging from 0 through 15 are displayed as hexadecimal characters 0 through F.

---

## Part 1 System Block Diagram

```mermaid
flowchart TD
    DATA["SW3-SW0"] --> RF["128 x 4 Register File"]

    ADDR["SW10-SW4"] --> SEL["Address Selection"]
    MODE["SW15"] --> SEL

    SEL -->|"Write Address"| RF
    SEL -->|"Read Address"| RF

    BTN["Down Pushbutton"] --> PULSE["Button Conditioning"]
    PULSE -->|"WE"| RF

    CLK["100 MHz Clock"] --> RF
    CLK --> PULSE

    RF -->|"data_r"| HEX["Hex-to-Seven-Segment"]
    HEX --> DISP["Seven-Segment Digit 0"]
```

---

## Part 1 FPGA Board Configuration

| Board Component | Verilog Signal | Function |
|---|---|---|
| 100 MHz oscillator | clk | System clock |
| SW0-SW3 | sw[3:0] | Four-bit write data |
| SW4-SW10 | sw[10:4] | Seven-bit address |
| SW15 | sw[15] | Address selection |
| BTND | btnD | Write enable |
| CA-CG | sseg[6:0] | Display segment controls |
| AN0-AN7 | an[7:0] | Display digit selection |
| DP | dp | Decimal point control |

SW11 through SW14 do not participate in the retained register file application logic.

---

## Register File Write Procedure

1. Set SW15 to LOW.
2. Configure the desired write address using SW4-SW10.
3. Configure the four-bit data using SW0-SW3.
4. Press the down pushbutton.
5. The recognized write-enable pulse loads the selected register.

## Register File Read Procedure

1. Set SW15 to HIGH.
2. Configure the desired read address using SW4-SW10.
3. Observe the hexadecimal value on the seven-segment display.

A button press is not required to read a stored register value.

The selected output changes combinationally when the read address changes.

---

## Example: Store Hexadecimal A at Address 25

### Address Configuration

Decimal address 25 corresponds to:

```text
0011001
```

### Data Configuration

Hexadecimal A corresponds to:

```text
1010
```

### Switch Configuration

| Board Switch | State |
|---|---|
| SW0 | LOW |
| SW1 | HIGH |
| SW2 | LOW |
| SW3 | HIGH |
| SW4 | HIGH |
| SW5 | LOW |
| SW6 | LOW |
| SW7 | HIGH |
| SW8 | HIGH |
| SW9 | LOW |
| SW10 | LOW |
| SW15 | LOW |

Press BTND to store the value.

Then set SW15 to HIGH while retaining the same address.

The expected seven-segment output is A.

---

## Expected Register File Verification

| Test | Operation | Address | Data | Expected Read Result |
|---|---|---|---|---|
| 1 | Write | 0 | 5 | 5 |
| 2 | Write | 25 | A | A |
| 3 | Write | 127 | F | F |
| 4 | Read | 0 | -- | 5 |
| 5 | Read | 25 | -- | A |
| 6 | Read | 127 | -- | F |
| 7 | Overwrite | 25 | 3 | 3 |
| 8 | Read | 0 | -- | 5 |
| 9 | Read | 127 | -- | F |

The expected results demonstrate independent storage locations, address decoding, data retention, and selective register updates.

These are functional reference cases, not newly captured simulation or hardware results.

---

## FPGA Resource Utilization

The theoretical number of storage flip-flops required by the register array is:

$$
128 \times 4=512
$$

The pushbutton conditioning circuit also describes a three-bit shift register.

| Component | RTL Storage Bits |
|---|---|
| Register array | 512 |
| Button shift register | 3 |
| Total nominal storage | 515 |

The theoretical storage count is not equivalent to a measured post-synthesis utilization report.

Vivado may optimize or transform the original RTL structures during synthesis.

The actual number of utilized FPGA flip-flops must be obtained from the Vivado utilization report.

No original utilization report is included in the retained source collection.

---

## Retained Register File Implementation Notes

The available simple_register_load module includes an active-low reset input.

However, the register instances inside the retained reg_file module do not explicitly connect reset_n.

The initial contents and reset behavior of the register array are therefore not established by an explicit reset connection in this retained configuration.

This interface detail is documented for reproducibility.

The original academic source files remain unchanged.

---

# Part 2 | Four-Bit Arithmetic Accumulator

## Overview

An accumulator is a storage register that retains the result of an arithmetic operation and makes that result available for subsequent operations.

Accumulators are commonly used in processor architectures, digital signal processing systems, counters, and arithmetic datapaths.

The retained accumulator implementation combines:

- A four-bit load-enabled register
- A four-bit adder/subtractor
- Arithmetic feedback
- Pushbutton pulse generation
- Active-low synchronous reset
- Hexadecimal seven-segment output

The stored accumulator value is continuously supplied to the arithmetic unit.

A recognized load pulse updates the register with the new arithmetic result.

---

## Accumulator Architecture

```mermaid
flowchart LR
    SW["SW3-SW0"] --> ADD["4-bit Adder/Subtractor"]

    REG["4-bit Accumulator Register"] -->|"Stored Value"| ADD
    ADD -->|"New Result"| REG

    MODE["SW15: Add/Sub"] --> ADD

    BTN["Down Pushbutton"] --> PULSE["Button Conditioning"]
    PULSE -->|"Load Pulse"| REG

    CLK["100 MHz Clock"] --> REG
    CLK --> PULSE

    RESET["CPU Reset: reset_n"] --> REG

    REG --> HEX["Hex-to-Seven-Segment"]
    HEX --> DISP["Seven-Segment Display"]
```

The feedback connection allows each operation to use the previously stored result.

---

## Accumulator Top-Level Interface

| Signal | Direction | Width | Description |
|---|---|---|---|
| clk | Input | 1 bit | System clock |
| sw | Input | 4 bits | Arithmetic operand |
| add_n | Input | 1 bit | Addition/subtraction selection |
| btnD | Input | 1 bit | Load pushbutton |
| reset_n | Input | 1 bit | Active-low synchronous reset |
| sseg | Output | 7 bits | Display segment controls |
| an | Output | 8 bits | Digit activation |
| dp | Output | 1 bit | Decimal point control |

---

## Internal Signal Configuration

```verilog
wire load;
wire [3:0] acc_value;
wire [3:0] result;
wire c_out;
wire overflow;
```

| Signal | Width | Function |
|---|---|---|
| load | 1 bit | Single-cycle register load enable |
| acc_value | 4 bits | Currently stored accumulator value |
| result | 4 bits | New arithmetic result |
| c_out | 1 bit | Arithmetic carry output |
| overflow | 1 bit | Signed arithmetic overflow |

The carry and overflow outputs are internal signals in the retained accumulator.

They are not connected to external status LEDs.

---

## Pushbutton Load Control

```verilog
button btn_down (
    .clk(clk),
    .in(btnD),
    .out(load)
);
```

The conditioned pushbutton signal controls when the accumulator updates.

Changing the arithmetic input switches changes the combinational result but does not immediately change the stored value.

The accumulator updates only when its register receives a recognized load pulse or an active reset.

---

## Adder/Subtractor Integration

```verilog
adder_subtractor #(
    .n(4)
) add_sub (
    .x(acc_value),
    .y(sw),
    .add_n(add_n),
    .s(result),
    .c_out(c_out),
    .overflow(overflow)
);
```

The first arithmetic operand is the currently stored accumulator value.

The second operand is supplied by the four slide switches.

### Addition Mode

When add_n is zero:

$$
A_{next}=(A_{current}+X)\bmod 16
$$

### Subtraction Mode

When add_n is one:

$$
A_{next}=(A_{current}-X)\bmod 16
$$

The operation order is the stored accumulator value minus the switch input.

### Operation Selection

| SW15 | add_n | Operation |
|---|---|---|
| LOW | 0 | Addition |
| HIGH | 1 | Subtraction |

---

# Supporting Arithmetic Architecture

## Adder/Subtractor

The adder_subtractor module reuses a parameterized ripple-carry adder.

The second operand passes through a controlled XOR operation.

```verilog
assign xored_y[k] = y[k] ^ add_n;
```

When add_n is zero, the second operand passes through unchanged.

When add_n is one, the second operand is inverted.

The same control signal is connected to the ripple-carry adder's initial carry input.

```verilog
rca_nbit #(.n(n)) adder0 (
    .x(x),
    .y(xored_y),
    .c_in(add_n),
    .s(s),
    .c_out(c_out)
);
```

This implements subtraction using two's-complement arithmetic.

$$
X-Y=X+\overline{Y}+1
$$

## Ripple-Carry Adder

The rca_nbit module uses a generate loop to instantiate full adders according to the selected arithmetic width.

For the accumulator, the arithmetic width is four bits.

The carry output of each full adder becomes the carry input of the following stage.

## Full Adder

The full_adder module combines two half adders and an OR operation.

## Half Adder

The half_adder module implements the fundamental arithmetic equations:

$$
S=X\oplus Y
$$

$$
C=X\cdot Y
$$

## Arithmetic Module Hierarchy

```mermaid
flowchart TD
    A["adder_subtractor"] --> B["rca_nbit"]
    B --> C["4 Full Adder Instances"]
    C --> D["2 Half Adders per Full Adder"]
```

This hierarchy demonstrates the reuse of arithmetic building blocks introduced in earlier laboratory assignments.

---

# Accumulator Storage and Feedback

## Register Integration

```verilog
simple_register_load #(
    .N(4)
) acc_reg (
    .clk(clk),
    .load(load),
    .reset_n(reset_n),
    .I(result),
    .Q(acc_value)
);
```

The register receives the newly calculated arithmetic result.

When load is asserted at a rising clock edge, the result becomes the new stored accumulator value.

The stored value is fed back into the adder/subtractor for subsequent operations.

## Reset Operation

The reset_n signal is connected directly to the load-enabled register.

When reset_n is LOW at a rising clock edge, the register is cleared to zero.

Reset takes priority over the load operation.

## Accumulator State Transition Table

| reset_n | load | add_n | Next Stored Value |
|---|---|---|---|
| 0 | X | X | 0 |
| 1 | 0 | X | Previous value |
| 1 | 1 | 0 | Previous value + input |
| 1 | 1 | 1 | Previous value - input |

Arithmetic results are stored using four bits.

---

## Arithmetic Range and Wraparound

The accumulator stores four-bit values.

Its unsigned range is:

$$
0 \leq A \leq 15
$$

Because only four bits are retained, arithmetic operations wrap around modulo 16.

### Addition Wraparound Example

```text
Accumulator = 1110 (14)
Input       = 0011 (3)

14 + 3 = 17

Stored Result = 0001 (1)
```

### Subtraction Wraparound Example

```text
Accumulator = 0010 (2)
Input       = 0101 (5)

2 - 5 = -3

Stored Result = 1101 (13 or hexadecimal D)
```

The hexadecimal display presents the stored four-bit pattern.

It does not distinguish between signed and unsigned interpretations.

---

# Accumulator Display Interface

The currently stored value is connected directly to the hexadecimal-to-seven-segment converter.

```verilog
hex2sseg display (
    .hex(acc_value),
    .sseg(sseg)
);

assign an = 8'b11111110;
assign dp = 1'b1;
```

Only the first seven-segment digit is active.

The display continuously represents the currently stored accumulator value.

The decimal point remains disabled.

## Hexadecimal Display Reference

| Decimal | Binary | Display |
|---|---|---|
| 0 | 0000 | 0 |
| 1 | 0001 | 1 |
| 2 | 0010 | 2 |
| 3 | 0011 | 3 |
| 4 | 0100 | 4 |
| 5 | 0101 | 5 |
| 6 | 0110 | 6 |
| 7 | 0111 | 7 |
| 8 | 1000 | 8 |
| 9 | 1001 | 9 |
| 10 | 1010 | A |
| 11 | 1011 | b |
| 12 | 1100 | C |
| 13 | 1101 | d |
| 14 | 1110 | E |
| 15 | 1111 | F |

---

# Part 2 FPGA Hardware Implementation

## Board Configuration

| Board Component | Verilog Signal | Function |
|---|---|---|
| 100 MHz oscillator | clk | System clock |
| SW0-SW3 | sw[3:0] | Four-bit arithmetic input |
| SW15 | add_n | Addition/subtraction selection |
| BTND | btnD | Load new result |
| CPU RESET | reset_n | Clear accumulator |
| CA-CG | sseg[6:0] | Segment controls |
| AN0-AN7 | an[7:0] | Display digit activation |
| DP | dp | Decimal point control |

The included lab4.xdc file corresponds to this accumulator top-level interface.

---

# FPGA Pin Constraints

## Clock Configuration

The original constraint file assigns the onboard oscillator to FPGA package pin E3.

```tcl
set_property -dict { PACKAGE_PIN E3 IOSTANDARD LVCMOS33 } [get_ports { clk }]

create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports { clk }]
```

The clock period is 10 ns, corresponding to a 100 MHz clock frequency.

## Switch Pin Assignments

| Board Switch | Verilog Port | Package Pin | I/O Standard |
|---|---|---|---|
| SW0 | sw[0] | J15 | LVCMOS33 |
| SW1 | sw[1] | L16 | LVCMOS33 |
| SW2 | sw[2] | M13 | LVCMOS33 |
| SW3 | sw[3] | R15 | LVCMOS33 |
| SW15 | add_n | V10 | LVCMOS33 |

## Pushbutton Pin Assignments

| Board Component | Verilog Port | Package Pin | I/O Standard |
|---|---|---|---|
| BTND | btnD | P18 | LVCMOS33 |
| CPU RESET | reset_n | C12 | LVCMOS33 |

## Seven-Segment Pin Assignments

| Segment | Verilog Port | Package Pin | I/O Standard |
|---|---|---|---|
| CA | sseg[0] | T10 | LVCMOS33 |
| CB | sseg[1] | R10 | LVCMOS33 |
| CC | sseg[2] | K16 | LVCMOS33 |
| CD | sseg[3] | K13 | LVCMOS33 |
| CE | sseg[4] | P15 | LVCMOS33 |
| CF | sseg[5] | T11 | LVCMOS33 |
| CG | sseg[6] | L18 | LVCMOS33 |
| DP | dp | H15 | LVCMOS33 |

The segment signals follow the gfedcba bit ordering.

## Anode Pin Assignments

| Display Anode | Verilog Port | Package Pin | I/O Standard |
|---|---|---|---|
| AN0 | an[0] | J17 | LVCMOS33 |
| AN1 | an[1] | J18 | LVCMOS33 |
| AN2 | an[2] | T9 | LVCMOS33 |
| AN3 | an[3] | J14 | LVCMOS33 |
| AN4 | an[4] | P14 | LVCMOS33 |
| AN5 | an[5] | T14 | LVCMOS33 |
| AN6 | an[6] | K2 | LVCMOS33 |
| AN7 | an[7] | U13 | LVCMOS33 |

## Electrical Configuration

All 24 active physical pin assignments in the retained accumulator constraints utilize LVCMOS33 signaling.

| Interface | Number of Pins |
|---|---|
| System clock | 1 |
| Arithmetic input switches | 4 |
| Operation select switch | 1 |
| Pushbutton and reset | 2 |
| Segment controls | 7 |
| Decimal point | 1 |
| Anode controls | 8 |
| Total | 24 |

The original XDC configuration is retained without modifications.

---

# Expected Accumulator Demonstrations

## Test 1: Reset

Press the CPU reset button.

The expected stored accumulator value is zero.

```text
Display: 0
```

## Test 2: Addition

Configure the input switches as:

```text
SW3-SW0 = 0101
SW15 = 0
```

Press the down pushbutton.

Starting from zero:

$$
0+5=5
$$

Expected display:

```text
5
```

## Test 3: Repeated Addition

Keep the input value at five and press the down pushbutton again.

$$
5+5=10
$$

Expected hexadecimal display:

```text
A
```

This demonstrates arithmetic accumulation rather than independent addition operations.

## Test 4: Subtraction

Configure the input switches as:

```text
SW3-SW0 = 0011
SW15 = 1
```

Press the down pushbutton.

$$
10-3=7
$$

Expected display:

```text
7
```

## Test 5: Data Retention

Change the arithmetic input switches without pressing the load button.

The combinational arithmetic result may change internally.

However, the stored accumulator value remains unchanged.

Expected display:

```text
7
```

## Test 6: Addition Wraparound

Starting with a stored value of seven, configure the input value to nine and select addition.

Press the down pushbutton.

$$
7+9=16
$$

The four-bit stored result wraps around to zero.

Expected display:

```text
0
```

## Test 7: Subtraction Wraparound

Starting from zero, configure the input value to one and select subtraction.

Press the down pushbutton.

$$
0-1=-1
$$

The stored four-bit result becomes 1111.

Expected hexadecimal display:

```text
F
```

---

## Accumulator Verification Sequence

Perform the following sequence beginning with a reset.

| Test | Previous Value | Input | Operation | Expected Stored Value | Display |
|---|---|---|---|---|---|
| 1 | Unknown | -- | Reset | 0 | 0 |
| 2 | 0 | 5 | Add | 5 | 5 |
| 3 | 5 | 5 | Add | 10 | A |
| 4 | 10 | 3 | Subtract | 7 | 7 |
| 5 | 7 | 2 | No load | 7 | 7 |
| 6 | 7 | 9 | Add | 0 | 0 |
| 7 | 0 | 1 | Subtract | 15 | F |
| 8 | 15 | 1 | Add | 0 | 0 |
| 9 | 0 | 8 | Add | 8 | 8 |
| 10 | 8 | -- | Reset | 0 | 0 |

These values illustrate expected sequential behavior, data retention, arithmetic feedback, reset priority, and four-bit arithmetic wraparound.

---

# Hierarchical Module Organization

## Part 1 Register File Hierarchy

```mermaid
flowchart TD
    A["reg_file_application"] --> B["button"]
    A --> C["reg_file"]
    A --> D["hex2sseg"]

    C --> E["Write Decoder"]
    C --> F["Read Decoder"]
    C --> G["128 Register Instances"]
    C --> H["128 Tri-State Read Drivers"]

    E --> I["decoder_generic"]
    F --> I

    G --> J["simple_register_load"]
```

## Part 2 Accumulator Hierarchy

```mermaid
flowchart TD
    A["accumulator"] --> B["button"]
    A --> C["adder_subtractor"]
    A --> D["simple_register_load"]
    A --> E["hex2sseg"]

    C --> F["rca_nbit"]
    F --> G["full_adder"]
    G --> H["half_adder"]
```

Both implementations demonstrate reusable hardware modules and hierarchical system construction.

---

# Register File and Accumulator Comparison

| Characteristic | Register File | Accumulator |
|---|---|---|
| Primary function | Store multiple values | Store arithmetic result |
| Storage locations | 128 | 1 |
| Bits per location | 4 | 4 |
| Nominal storage | 512 bits | 4 bits |
| Address selection | Required | Not required |
| Write/load enable | Pushbutton | Pushbutton |
| Arithmetic feedback | No | Yes |
| Read selection | Combinational | Direct register output |
| Display | Selected stored value | Current accumulated value |
| Clock required | Yes | Yes |

The two applications demonstrate different uses of sequential storage in digital system architecture.

---

# Repository Structure

```text
04-Register-File-and-Accumulator/
|
|-- README.md
|
|-- reg_file.v
|-- reg_file_application.v
|-- simple_register_load.v
|
|-- accumulator.v
|-- button.v
|-- decoder_generic.v
|-- hex2sseg.v
|
|-- adder_subtractor.v
|-- rca_nbit.v
|-- full_adder.v
|-- half_adder.v
|
`-- lab4.xdc
```

---

## Source Code Documentation

### Part 1: Register File

| File | Description |
|---|---|
| [reg_file.v](./reg_file.v) | Parameterized register array with independent read and write interfaces |
| [reg_file_application.v](./reg_file_application.v) | Integrated register file hardware demonstration |
| [simple_register_load.v](./simple_register_load.v) | Parameterized load-enabled register |

### Part 2: Accumulator

| File | Description |
|---|---|
| [accumulator.v](./accumulator.v) | Four-bit arithmetic accumulator with feedback |
| [adder_subtractor.v](./adder_subtractor.v) | Parameterized addition/subtraction circuit |
| [rca_nbit.v](./rca_nbit.v) | Parameterized ripple-carry adder |
| [full_adder.v](./full_adder.v) | Single-bit full adder |
| [half_adder.v](./half_adder.v) | Single-bit half adder |

### Supporting Modules

| File | Description |
|---|---|
| [button.v](./button.v) | Pushbutton sampling and single-cycle pulse generation |
| [decoder_generic.v](./decoder_generic.v) | Parameterized one-hot binary decoder |
| [hex2sseg.v](./hex2sseg.v) | Active-low hexadecimal segment encoder |

### FPGA Constraints

| File | Description |
|---|---|
| [lab4.xdc](./lab4.xdc) | Accumulator clock configuration and physical FPGA pin assignments |

All eleven available original Verilog files and the original XDC file are preserved.

Filename suffixes associated with duplicate downloads are removed for repository organization without modifying the source contents.

Several supporting modules originate from instructor-provided starter code and previous laboratory implementations.

---

# Build and Run

## Requirements

- Xilinx Vivado 2022.2
- Digilent Nexys A7-100T development board
- USB programming cable
- Included Verilog source files
- Compatible XDC constraints

## Part 1: Register File

1. Open Xilinx Vivado.
2. Create a new RTL project.
3. Select xc7a100tcsg324-1 as the target FPGA device.
4. Add reg_file.v.
5. Add reg_file_application.v.
6. Add simple_register_load.v.
7. Add button.v, decoder_generic.v, and hex2sseg.v.
8. Set reg_file_application as the top-level module.
9. Configure a separate XDC constraint file for the Part 1 interface.
10. Review the register reset connection in the retained source.
11. Run synthesis and implementation.
12. Generate the bitstream.
13. Program the Nexys A7-100T development board.
14. Configure the desired data and write address.
15. Press BTND to store the value.
16. Select read-address mode.
17. Observe the selected register value.

The included lab4.xdc file is configured for Part 2 and should not be directly applied to the Part 1 top-level module.

## Part 2: Accumulator

1. Open Xilinx Vivado.
2. Create a new RTL project.
3. Select xc7a100tcsg324-1 as the target FPGA device.
4. Add accumulator.v.
5. Add simple_register_load.v.
6. Add button.v and hex2sseg.v.
7. Add adder_subtractor.v, rca_nbit.v, full_adder.v, and half_adder.v.
8. Add lab4.xdc as the constraint file.
9. Set accumulator as the top-level module.
10. Run synthesis.
11. Run implementation.
12. Generate the bitstream.
13. Connect the Nexys A7-100T development board.
14. Open Vivado Hardware Manager.
15. Program the FPGA.
16. Press the CPU reset button.
17. Configure the arithmetic operand using SW0-SW3.
18. Select addition or subtraction using SW15.
19. Press BTND to update the accumulator.
20. Observe the stored hexadecimal result.

---

# Functional Validation

The original laboratory assignment received full academic credit.

The retained source collection includes both laboratory applications and their supporting register, arithmetic, decoder, pushbutton, and display modules.

Static source review covers:

- Parameterized register generation
- Clock-driven register storage
- Load-enable control
- Synchronous active-low reset
- Independent read and write address decoding
- Shared address-switch selection
- Tri-state read-bus logic
- Pushbutton pulse generation
- Four-bit arithmetic accumulation
- Arithmetic feedback
- Modulo-16 wraparound
- Hexadecimal display interfacing
- Physical FPGA pin assignments
- 100 MHz clock configuration

The documented test cases represent expected functional behavior derived from the original laboratory requirements and retained RTL.

The original simulation testbenches, waveform screenshots, and utilization report are not included in this source collection.

No new Vivado simulation, synthesis, timing analysis, or physical FPGA verification has been performed for this portfolio.

The original academic implementations have been preserved without functional modifications.

---

# Engineering Skills Demonstrated

## Sequential Digital Logic

- Flip-flop-based storage
- Clocked sequential circuits
- Load-enabled registers
- Register state retention
- Synchronous reset
- Next-state logic
- Clock-driven arithmetic updates
- Feedback architectures

## Memory Architecture

- Parameterized register files
- Multi-word data storage
- Independent read and write interfaces
- Address decoding
- One-hot selection
- Shared data buses
- Tri-state buffers
- High-impedance representation
- Storage capacity calculations

## Verilog HDL

- Parameterized module design
- Clocked always blocks
- Combinational always blocks
- Blocking and nonblocking assignments
- Generate loops
- Hierarchical module instantiation
- Named port connections
- Multi-dimensional signal arrays
- Reduction operators
- Conditional operators
- Concatenation and replication

## Digital Arithmetic

- Accumulator architecture
- Addition and subtraction
- Two's-complement arithmetic
- Ripple-carry addition
- Arithmetic feedback
- Fixed-width arithmetic
- Overflow and wraparound
- Hexadecimal number representation

## FPGA Hardware Development

- System clock configuration
- Asynchronous input sampling
- Pushbutton conditioning
- Edge detection
- Physical switch interfacing
- Seven-segment display control
- XDC constraint configuration
- FPGA pin mapping
- Synthesis and implementation workflow
- Resource utilization analysis

---

# Relationship to Previous Laboratories

```mermaid
flowchart LR
    A["Lab 00: Multiplexers"] --> B["Lab 01: Arithmetic"]
    B --> C["Lab 02: Binary-to-BCD"]
    C --> D["Lab 03: Display Drivers"]
    D --> E["Lab 04: Registers"]
    E --> F["Clock-Driven Digital Systems"]
```

Lab 00 introduced hierarchical combinational design.

Lab 01 introduced reusable arithmetic circuits.

Lab 02 introduced numerical conversion architectures.

Lab 03 introduced parameterized decoders and seven-segment display interfacing.

Lab 04 extends these concepts into sequential digital systems by incorporating clock-driven storage, register arrays, pushbutton control, and arithmetic feedback.

The register and clocking concepts introduced in this laboratory establish a foundation for subsequent counters, display refresh controllers, timers, and finite state machines.

---

## Applications

The concepts demonstrated in this project are relevant to:

- Processor register files
- Arithmetic logic units
- Central processing units
- Digital signal processing
- Embedded digital systems
- FPGA-based memory systems
- Digital counters
- Hardware accumulators
- Control systems
- Digital instrumentation
- Reusable sequential RTL components

---

## Academic Context

| Category | Information |
|---|---|
| University | Cal Poly Pomona |
| Course | ECE 3300 |
| Laboratory | Lab 04 |
| Topic | Registers |
| Platform | Artix-7 FPGA |
| Primary Designs | Register File and Accumulator |
| Academic Result | Full Credit |

## Acknowledgments

Developed as part of ECE 3300 coursework at California State Polytechnic University, Pomona.

The original laboratory instructions, supporting register modules, arithmetic building blocks, and instructional materials were provided by the course instructor.

The project incorporates reusable hardware modules developed throughout previous laboratory assignments.

The hardware platform and board-level pin definitions are provided by Digilent, utilizing Xilinx Artix-7 FPGA technology.

Original academic implementations are preserved for engineering portfolio documentation.

---

## Navigation

[Previous Lab: Combinational-Circuit Building Blocks](../03-Combinational-Circuit-Building-Blocks/README.md)

[Return to Artix-7 FPGA Digital Design Portfolio](../README.md)
