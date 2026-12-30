`timescale 1ns/1ps
module vending_machine (
    input  wire clk,
    input  wire reset,   // synchronous, active high
    input  wire N,       // nickel pulse (5 cents)
    input  wire D,       // dime pulse (10 cents)
    output wire open     // release newspaper
);
    localparam S0 = 2'b00, S5 = 2'b01, S10 = 2'b10, S15 = 2'b11;
    reg [1:0] state, next_state;

    // State register
    always @(posedge clk)
        if (reset) state <= S0;
        else       state <= next_state;

    // Next-state logic
    always @(*) begin
        next_state = state;
        case (state)
            S0, S15: case ({N, D})
                         2'b10:   next_state = S5;
                         2'b01:   next_state = S10;
                         default: next_state = S0;
                     endcase
            S5:      case ({N, D})
                         2'b10:   next_state = S10;
                         2'b01:   next_state = S15;
                         default: next_state = S5;
                     endcase
            S10:     case ({N, D})
                         2'b10, 2'b01: next_state = S15;
                         default:      next_state = S10;
                     endcase
            default: next_state = S0;
        endcase
    end

    // Moore output
    assign open = (state == S15);
endmodule
