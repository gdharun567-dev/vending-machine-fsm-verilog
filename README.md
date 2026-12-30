# Newspaper Vending Machine FSM (Verilog)

A 4-state Moore machine for a 15-cent coin-operated newspaper vending machine.

- Accepts nickels (5¢) and dimes (10¢)
- Opens the door at 15¢ or more and returns no change
- States: S0, S5, S10, S15

## Files
- `vending_machine.v`: design
- `tb_vending_machine.v`: self-checking testbench

## Run
    iverilog -g2012 -o sim vending_machine.v tb_vending_machine.v
    vvp sim

Result: 28 checks, 0 errors.
