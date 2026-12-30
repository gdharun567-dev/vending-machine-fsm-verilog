`timescale 1ns/1ps
module tb_vending_machine;
    reg clk = 0, reset = 1, N = 0, D = 0;
    wire open;
    integer errors = 0, checks = 0;

    vending_machine dut (.clk(clk), .reset(reset), .N(N), .D(D), .open(open));

    always #5 clk = ~clk;

    // Apply one cycle of input, then check state and output
    task step(input n_in, input d_in, input [1:0] exp_state);
        begin
            @(negedge clk); N = n_in; D = d_in;
            @(posedge clk); #1;
            checks = checks + 1;
            if (dut.state !== exp_state || open !== (exp_state == 2'b11)) begin
                errors = errors + 1;
                $display("FAIL t=%0t N=%b D=%b state=%b open=%b expected=%b",
                         $time, n_in, d_in, dut.state, open, exp_state);
            end else
                $display("PASS t=%0t N=%b D=%b state=%b open=%b",
                         $time, n_in, d_in, dut.state, open);
        end
    endtask

    task do_reset;
        begin
            @(negedge clk); reset = 1; N = 0; D = 0;
            @(negedge clk); reset = 0;
        end
    endtask

    initial begin
        $dumpfile("vending.vcd");
        $dumpvars(0, tb_vending_machine);
        do_reset;

        $display("-- Test 1: N N N");
        step(1,0,2'b01); step(1,0,2'b10); step(1,0,2'b11); step(0,0,2'b00);
        $display("-- Test 2: N D");
        step(1,0,2'b01); step(0,1,2'b11); step(0,0,2'b00);
        $display("-- Test 3: D N");
        step(0,1,2'b10); step(1,0,2'b11); step(0,0,2'b00);
        $display("-- Test 4: D D (no change returned)");
        step(0,1,2'b10); step(0,1,2'b11); step(0,0,2'b00);
        $display("-- Test 5: N N D (no change returned)");
        step(1,0,2'b01); step(1,0,2'b10); step(0,1,2'b11); step(0,0,2'b00);
        $display("-- Test 6: idle cycles hold credit");
        step(1,0,2'b01); step(0,0,2'b01); step(1,0,2'b10); step(0,0,2'b10);
        $display("-- Test 7: N and D together ignored");
        step(1,1,2'b10);
        $display("-- Test 8: reset clears credit");
        do_reset; step(0,0,2'b00);
        $display("-- Test 9: coin during dispense");
        step(0,1,2'b10); step(1,0,2'b11); step(0,1,2'b10); step(1,0,2'b11); step(0,0,2'b00);

        $display("Checks: %0d  Errors: %0d", checks, errors);
        $finish;
    end
endmodule
