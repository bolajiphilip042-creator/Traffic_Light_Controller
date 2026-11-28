# Task 1: Independent Research

## 1. What is a Finite State Machine (FSM)?
A **Finite State Machine** is a digital model with a fixed number of **states**. At any time it is in exactly one state, and it moves between states by defined rules, usually on a clock edge. FSMs suit sequential control tasks such as traffic lights and vending machines.

## 2. States and state transitions
- A **state** is a stored condition of the system, held in flip-flops.
- A **transition** is a move from the current state to the next one.
- A **state diagram** shows states as circles and transitions as arrows. A **transition table** lists the same information in rows.

## 3. Moore vs Mealy
| | **Moore** | **Mealy** |
|---|---|---|
| Output depends on | Current state only | Current state and inputs |
| Output timing | Changes only at clock edges (glitch-free) | Can change as soon as an input changes |
| Fit for this project | **Yes**: lights depend only on the state | Not needed: no sensor inputs |

## 4. Implementing an FSM in Verilog
Common style: (1) a state register with reset, (2) next-state logic using `case`, (3) output logic using `case`. States are named with `parameter` or `localparam`.

## 5. Digital clock and why it is needed
A **clock** is a repeating square wave. Sequential circuits update their stored values on a clock edge, so all parts of the design change together at known instants.

## 6. Using a counter to measure time
A **counter** adds 1 on each clock edge. If the clock period is T, counting N ticks measures N x T seconds. When the count reaches the target, the FSM moves to the next state and the counter resets. Counting starts at 0, so a 10-tick state ends at count 9.

## References
1. HDLBits: https://hdlbits.01xz.net/wiki/Main_Page
2. Nandland: https://nandland.com/
3. EDA Playground: https://www.edaplayground.com/
