`timescale 1ns/1ps

module fifo_8_8_tb;

    reg clk, rst;
    reg w_enb, r_enb;
    reg [7:0] d_in;

    wire full, empty;
    wire [7:0] d_out;

    // DUT
    FIFO_8_8 dut (
        .clk(clk),
        .rst(rst),
        .w_enb(w_enb),
        .r_enb(r_enb),
        .d_in(d_in),
        .full(full),
        .empty(empty),
        .d_out(d_out)
    );

    // Reference model
    reg [7:0] ref_mem [0:7];

    integer ref_wptr, ref_rptr;
    integer ref_count;
    integer errors;
    integer i;

    // Clock generation
    always #5 clk = ~clk;

    // Check FIFO flags
    task check_flags;
    begin
        if (full !== (ref_count == 8)) begin
            $display("FAIL: FULL mismatch");
            errors = errors + 1;
        end

        if (empty !== (ref_count == 0)) begin
            $display("FAIL: EMPTY mismatch");
            errors = errors + 1;
        end
    end
    endtask

    // Reset FIFO and reference model
    task reset_fifo;
    begin
        @(negedge clk);

        rst = 1;
        w_enb = 0;
        r_enb = 0;
        d_in = 0;

        @(posedge clk);
        #1;

        ref_wptr = 0;
        ref_rptr = 0;
        ref_count = 0;

        if (d_out !== 8'h00) begin
            $display("FAIL: Reset output mismatch");
            errors = errors + 1;
        end

        check_flags();

        @(negedge clk);
        rst = 0;
    end
    endtask

    // Perform one FIFO transaction
    task fifo_cycle;
        input wr;
        input rd;
        input [7:0] data;

        reg wr_ok;
        reg rd_ok;
        reg [7:0] expected_data;

        begin
            @(negedge clk);

            w_enb = wr;
            r_enb = rd;
            d_in = data;

            // Determine accepted operations
            wr_ok = wr && !full;
            rd_ok = rd && !empty;

            if (rd_ok)
                expected_data = ref_mem[ref_rptr];

            @(posedge clk);
            #1;

            // Check read data
            if (rd_ok) begin

                if (d_out !== expected_data) begin
                    $display(
                        "FAIL: Data mismatch. Expected=%h Got=%h",
                        expected_data, d_out
                    );
                    errors = errors + 1;
                end

                ref_rptr = (ref_rptr + 1) % 8;
                ref_count = ref_count - 1;
            end

            // Update reference memory
            if (wr_ok) begin

                ref_mem[ref_wptr] = data;

                ref_wptr = (ref_wptr + 1) % 8;
                ref_count = ref_count + 1;
            end

            check_flags();

        end
    endtask

    // Test sequence
    initial begin

        clk = 0;
        rst = 0;
        w_enb = 0;
        r_enb = 0;
        d_in = 0;

        ref_wptr = 0;
        ref_rptr = 0;
        ref_count = 0;
        errors = 0;

        // 1. Reset
        reset_fifo();

        // 2. Read from empty FIFO
        fifo_cycle(0, 1, 8'h00);

        // 3. Fill FIFO
        for (i = 0; i < 8; i = i + 1)
            fifo_cycle(1, 0, 8'h10 + i[7:0]);

        // 4. Write when full
        fifo_cycle(1, 0, 8'hEE);

        // 5. Simultaneous read and write when full
        fifo_cycle(1, 1, 8'hEF);

        // 6. Read remaining data
        for (i = 0; i < 7; i = i + 1)
            fifo_cycle(0, 1, 8'h00);

        // 7. Pointer wraparound
        for (i = 0; i < 8; i = i + 1)
            fifo_cycle(1, 0, 8'h20 + i[7:0]);

        for (i = 0; i < 8; i = i + 1)
            fifo_cycle(0, 1, 8'h00);

        // 8. Simultaneous read and write
        for (i = 0; i < 4; i = i + 1)
            fifo_cycle(1, 0, 8'h30 + i[7:0]);

        fifo_cycle(1, 1, 8'h44);

        for (i = 0; i < 4; i = i + 1)
            fifo_cycle(0, 1, 8'h00);

        // 9. Simultaneous read and write when empty
        fifo_cycle(1, 1, 8'hA5);
        fifo_cycle(0, 1, 8'h00);

        // 10. Reset during operation
        fifo_cycle(1, 0, 8'h51);
        fifo_cycle(1, 0, 8'h52);
        fifo_cycle(1, 0, 8'h53);

        reset_fifo();

        // 11. Confirm empty after reset
        fifo_cycle(0, 1, 8'h00);

        if (errors == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("TEST FAILED: %0d errors", errors);

        $finish;

    end

endmodule
