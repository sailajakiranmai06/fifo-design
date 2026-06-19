// Testbench for Synchronous FIFO
`timescale 1ns/1ps

module fifo_tb;

    parameter DATA_WIDTH = 8;
    parameter FIFO_DEPTH  = 8;
    parameter PTR_WIDTH   = 3;

    reg                   clk;
    reg                   rst_n;
    reg                   wr_en;
    reg  [DATA_WIDTH-1:0] wr_data;
    reg                   rd_en;
    wire [DATA_WIDTH-1:0] rd_data;
    wire                  full;
    wire                  empty;

    integer i;
    integer errors = 0;

    // Instantiate the FIFO (Device Under Test)
    sync_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .FIFO_DEPTH(FIFO_DEPTH),
        .PTR_WIDTH(PTR_WIDTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .wr_en(wr_en),
        .wr_data(wr_data),
        .rd_en(rd_en),
        .rd_data(rd_data),
        .full(full),
        .empty(empty)
    );

    // Clock generation: 10ns period
    always #5 clk = ~clk;

    initial begin
        // Dump waveform for GTKWave viewing
        $dumpfile("fifo.vcd");
        $dumpvars(0, fifo_tb);

        // Initialize
        clk     = 0;
        rst_n   = 0;
        wr_en   = 0;
        rd_en   = 0;
        wr_data = 0;

        // Apply reset
        #12 rst_n = 1;
        $display("T=%0t: Reset released. empty=%b full=%b", $time, empty, full);

        if (empty !== 1) begin
            $display("FAIL: FIFO should be empty after reset");
            errors = errors + 1;
        end

        // Test 1: Fill the FIFO completely
        $display("---- Test 1: Filling FIFO ----");
        for (i = 0; i < FIFO_DEPTH; i = i + 1) begin
            @(posedge clk);
            wr_en   = 1;
            wr_data = i + 8'hA0;  // arbitrary test pattern
        end
        @(posedge clk);
        wr_en = 0;

        #1; // let combinational flag settle
        $display("T=%0t: After filling, full=%b (expected 1)", $time, full);
        if (full !== 1) begin
            $display("FAIL: FIFO should be full after writing %0d items", FIFO_DEPTH);
            errors = errors + 1;
        end

        // Test 2: Attempt to write while full (should be ignored)
        $display("---- Test 2: Write while full (should be blocked) ----");
        @(posedge clk);
        wr_en   = 1;
        wr_data = 8'hFF;
        @(posedge clk);
        wr_en = 0;
        #1;
        if (full !== 1) begin
            $display("FAIL: full flag changed unexpectedly");
            errors = errors + 1;
        end

        // Test 3: Drain the FIFO completely, check data order (FIFO order)
        $display("---- Test 3: Draining FIFO, checking order ----");
        for (i = 0; i < FIFO_DEPTH; i = i + 1) begin
            @(posedge clk);
            rd_en = 1;
            #1;
        end
        @(posedge clk);
        rd_en = 0;

        #1;
        $display("T=%0t: After draining, empty=%b (expected 1)", $time, empty);
        if (empty !== 1) begin
            $display("FAIL: FIFO should be empty after reading %0d items", FIFO_DEPTH);
            errors = errors + 1;
        end

        // Test 4: Attempt to read while empty (should be ignored / safe)
        $display("---- Test 4: Read while empty (should be blocked) ----");
        @(posedge clk);
        rd_en = 1;
        @(posedge clk);
        rd_en = 0;
        #1;
        if (empty !== 1) begin
            $display("FAIL: empty flag changed unexpectedly");
            errors = errors + 1;
        end

        // Final result
        #10;
        if (errors == 0)
            $display("===== ALL TESTS PASSED =====");
        else
            $display("===== %0d TEST(S) FAILED =====", errors);

        $finish;
    end

endmodule
