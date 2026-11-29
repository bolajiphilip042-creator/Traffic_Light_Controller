# Digital Traffic Light Controller (Verilog HDL)

**OHN Paired GitHub Assignment, Open Hardware Nexus**

Contributors:
- Olanrewaju Philip Bolaji (@bolajiphilip042-creator)
- @gideonoluwabukunmiojo-source

**Quick summary (short version):** a Moore FSM with four states controls two roads (A and B). A counter counts clock ticks: 10 for each green and 3 for each yellow. After the last state it returns to the first, forever. Inputs are `clk` and `reset`; outputs are the six lights. The simulation log and waveform below confirm the sequence, the durations, and that both roads are never green together.

---

## 1. Project Overview and Objectives

A **traffic light controller** regulates vehicles at a road intersection using a fixed sequence of signals. This project designs and implements one for a **two-road intersection (Road A and Road B)** in **Verilog HDL**, using a **Finite State Machine (FSM)** and a **counter-based timer**.

**Objectives**
- Research FSMs, clocks and counters.
- Design the controller (states, diagram, transition table).
- Implement it in Verilog.
- Verify it with a testbench and waveforms.
- Document it and collaborate through GitHub (issues, branches, pull requests, reviews).

## 2. Problem Statement and System Requirements

| # | Requirement | How it is met |
|---|---|---|
| 1 | Control two roads (A and B) | Six outputs, three per road |
| 2 | Independent Red, Yellow, Green per road | `A_red/A_yellow/A_green`, `B_red/B_yellow/B_green` |
| 3 | Both roads never Green together | Each state turns on at most one green |
| 4 | Green to Red passes through Yellow | S0 to S1 for Road A, S2 to S3 for Road B |
| 5 | A Green means B Red, and vice versa | Fixed light pattern in every state |
| 6 | Runs continuously | S3 returns to S0 |
| 7 | Implemented as an FSM | `state` register with four states |
| 8 | Clock and counter timing | Counter counts clock ticks to set each duration |

**Required sequence**

| State | Road A | Road B | Duration |
|---|---|---|---|
| 1 (S0) | Green | Red | 10 s |
| 2 (S1) | Yellow | Red | 3 s |
| 3 (S2) | Red | Green | 10 s |
| 4 (S3) | Red | Yellow | 3 s |

## 3. FSM Concepts Applied

- **State:** the condition the system is in. Here it is "which lights are on".
- **State transition:** a move from one state to the next. Here it happens when the timer finishes.
- **Moore machine:** outputs depend **only on the current state**. This design is a Moore machine, because the lights are decided by the state alone.
- **Mealy machine:** outputs depend on the state **and the inputs**. It is not needed here, because there are no sensors or buttons.

More detail: [`docs/research.md`](docs/research.md)

## 4. Design Methodology

1. Listed the required behaviours from the specification.
2. Identified four states and the lights for each.
3. Drew the state diagram and wrote the transition table.
4. Chose a counter-based timer: the counter counts clock ticks, and the FSM moves on when the count reaches the state's duration.
5. Wrote the Verilog in two parts: (1) state and counter, (2) light outputs.
6. Wrote a testbench, simulated on EDA Playground, and checked the waveform and log.

### Inputs and Outputs

| Signal | Direction | Description |
|---|---|---|
| `clk` | input | Clock |
| `reset` | input | Synchronous, active-high. Forces state S0 |
| `A_red`, `A_yellow`, `A_green` | output | Road A lights |
| `B_red`, `B_yellow`, `B_green` | output | Road B lights |

### States and Outputs

| State | Road A | Road B | Duration | Counter ends at |
|---|---|---|---|---|
| S0 | Green | Red | 10 s | 9 |
| S1 | Yellow | Red | 3 s | 2 |
| S2 | Red | Green | 10 s | 9 |
| S3 | Red | Yellow | 3 s | 2 |

### State Diagram

```mermaid
stateDiagram-v2
    [*] --> S0 : reset
    S0 --> S1 : 10 s
    S1 --> S2 : 3 s
    S2 --> S3 : 10 s
    S3 --> S0 : 3 s
```

### State Transition Table

| Current state | Timer done? | Next state |
|---|---|---|
| S0 (A Green, B Red) | No | S0 |
| S0 (A Green, B Red) | Yes | S1 |
| S1 (A Yellow, B Red) | No | S1 |
| S1 (A Yellow, B Red) | Yes | S2 |
| S2 (A Red, B Green) | No | S2 |
| S2 (A Red, B Green) | Yes | S3 |
| S3 (A Red, B Yellow) | No | S3 |
| S3 (A Red, B Yellow) | Yes | S0 |
| Any | `reset = 1` | S0 |

## 5. Clock and Timing Mechanism

A **clock** is a signal that repeatedly switches between 0 and 1. Sequential circuits update only on its rising edge, so everything changes together and behaves predictably.

Time is measured by **counting clock ticks**:
- The `counter` adds 1 on every rising clock edge.
- When the counter reaches the end value for the current state, the FSM moves to the next state and the counter resets to 0.
- The counter starts at 0, so **10 ticks end at count 9**, and **3 ticks end at count 2**.

In simulation, **1 clock tick = 1 second** (the clock period is 10 ns). On real hardware the clock is much faster, so the counter would need to count many more ticks, or a clock divider would be added, to make one second.

## 6. Verilog Implementation Overview

File: [`rtl/traffic_light_controller.v`](rtl/traffic_light_controller.v)

- **Four states** are named with `parameter` (S0 to S3).
- **Part 1, state and counter** (`always @(posedge clk)`): on reset the FSM goes to S0 and the counter clears. Otherwise, in each state, the counter either counts up or, at the end value, moves to the next state and clears.
- **Part 2, outputs** (`always @(*)`): all lights start off, then a `case` on the state turns on the correct ones. This makes it a Moore machine.

## 7. Simulation Procedure and Results

Testbench: [`tb/traffic_light_controller_tb.v`](tb/traffic_light_controller_tb.v)

**How to run (EDA Playground)**
1. Choose **Verilog** with **Icarus Verilog**, and tick **Open EPWave after run**.
2. Paste the testbench in the left pane and the design in the right pane.
3. Click **Run**.
4. In EPWave, click **Get Signals**, add all signals, and zoom out to fit.

**What the testbench does**
- Generates a clock (flips every 5 ns, so one tick is 10 ns).
- Holds `reset` high for 12 ns, then releases it.
- Prints the lights each time they change (`$monitor`).
- Prints `ERROR` if both roads are ever green at the same time.
- Runs for 600 ns, then finishes.

**Console output (from EDA Playground)**

```
time=0    A(R,Y,G)=xxx  B(R,Y,G)=xxx
time=5    A(R,Y,G)=001  B(R,Y,G)=100
time=105  A(R,Y,G)=010  B(R,Y,G)=100
time=135  A(R,Y,G)=100  B(R,Y,G)=001
time=235  A(R,Y,G)=100  B(R,Y,G)=010
time=265  A(R,Y,G)=001  B(R,Y,G)=100
time=365  A(R,Y,G)=010  B(R,Y,G)=100
time=395  A(R,Y,G)=100  B(R,Y,G)=001
time=495  A(R,Y,G)=100  B(R,Y,G)=010
time=525  A(R,Y,G)=001  B(R,Y,G)=100
```

`A(R,Y,G)=001` means Road A: Red 0, Yellow 0, Green 1, so Road A is green.

**Verification**

| Requirement | Evidence |
|---|---|
| Sequence follows the spec | A green, A yellow, B green, B yellow, then repeat |
| State durations | 5 to 105 (100 ns = 10 ticks), 105 to 135 (3 ticks), 135 to 235 (10 ticks), 235 to 265 (3 ticks) |
| Both roads never green together | No `ERROR` line in the log; waveform shows no overlap |
| Returns to first state | At 265 and 525 the lights return to A green, B red |
| Reset starts the controller | The `x` values at time 0 become A green at the first clock tick, which applies reset |

**Waveform**

![Full sequence waveform](Screenshot%202026-11-25%20170636.png)

**Console log screenshot**

![Console output](Screenshot_20261128-130157.jpg)

## 8. Challenges and Solutions

| Challenge | Solution |
|---|---|
| Counting 10 seconds: the state seemed to need `counter == 10` | The counter starts at 0, so 10 ticks end at count 9 (and 3 ticks at count 2) |
| EPWave opened with an empty window | Clicked **Get Signals** and added each signal once |
| Outputs showed `x` at time 0 | The circuit has no value until the first clock tick applies reset; this is expected |
| Real one-second delays would make simulation huge | Treated one clock tick as one second in simulation |
| Working in a pair without overwriting each other | One branch per issue, pull requests, and review before merging |

## 9. Repository Structure

```
Traffic_Light_Controller/
├── README.md
├── rtl/traffic_light_controller.v
├── tb/traffic_light_controller_tb.v
├── docs/research.md
├── docs/design.md
├── Screenshot 2026-11-25 170636.png   (waveform)
└── Screenshot_20261128-130157.jpg     (console log)
```

## 10. Team Contributions

| Issue | Task | Done by | Reviewed by |
|---|---|---|---|
| #1 | Research notes | @bolajiphilip042-creator | @gideonoluwabukunmiojo-source |
| #2 | Design document (state diagram and table) | @gideonoluwabukunmiojo-source | @bolajiphilip042-creator |
| #3 | Verilog design | @bolajiphilip042-creator | @gideonoluwabukunmiojo-source |
| #4 | Testbench | @gideonoluwabukunmiojo-source | @bolajiphilip042-creator |
| #5 | Simulation waveform and log | @bolajiphilip042-creator | @gideonoluwabukunmiojo-source |
| #6 | README | @bolajiphilip042-creator | @gideonoluwabukunmiojo-source |
| #7 | Cross-review of pull requests | Both | Both |

## 11. References and Learning Resources

- HDLBits: https://hdlbits.01xz.net/wiki/Main_Page
- EDA Playground: https://www.edaplayground.com/
- Nandland: https://nandland.com/
- Markdown Guide: https://www.markdownguide.org/
- Git and GitHub for Beginners: https://youtu.be/tRZGeaHPoaw
- GitHub Collaboration: https://youtu.be/MnUd31TvBoU
