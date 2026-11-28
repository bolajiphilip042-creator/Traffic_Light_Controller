# System Design

## Operation
The controller runs two roads (A and B) through four states in a loop.
A counter counts clock ticks; when it reaches the state's duration,
the FSM moves to the next state and the counter resets.

## Inputs and Outputs
| Signal | Direction | Meaning |
|---|---|---|
| clk | input | clock |
| reset | input | forces state S0 |
| A_red, A_yellow, A_green | output | Road A lights |
| B_red, B_yellow, B_green | output | Road B lights |

## States
| State | Road A | Road B | Duration |
|---|---|---|---|
| S0 | Green | Red | 10 s |
| S1 | Yellow | Red | 3 s |
| S2 | Red | Green | 10 s |
| S3 | Red | Yellow | 3 s |

## State Diagram
```mermaid
stateDiagram-v2
    [*] --> S0 : reset
    S0 --> S1 : 10 s
    S1 --> S2 : 3 s
    S2 --> S3 : 10 s
    S3 --> S0 : 3 s
