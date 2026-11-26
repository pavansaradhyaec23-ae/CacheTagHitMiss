`timescale 1ns/1ps

module cache_tag_controller_tb;

    reg         clk;
    reg         rst;
    reg         access;
    reg  [7:0]  addr;

    wire        hit;
    wire        miss;
    wire [31:0] hit_count;
    wire [31:0] access_count;

    integer expected_hits;
    integer expected_accesses;

    // Save the lookup result BEFORE the rising edge.
    // After a miss is serviced, the live combinational output can change
    // from MISS to HIT because the tag/valid bit has just been updated.
    reg sampled_hit;
    reg sampled_miss;

    cache_tag_controller dut (
        .clk          (clk),
        .rst          (rst),
        .access       (access),
        .addr         (addr),
        .hit          (hit),
        .miss         (miss),
        .hit_count    (hit_count),
        .access_count (access_count)
    );

    // 10 ns clock period
    always #5 clk = ~clk;

    task do_access;
        input [7:0] test_addr;
        input       expected_hit;
        input       expected_miss;
        begin
            // Drive inputs away from the active clock edge.
            @(negedge clk);
            addr   = test_addr;
            access = 1'b1;
            #1;

            // Capture the result for this request before the cache updates.
            sampled_hit  = hit;
            sampled_miss = miss;

            if (sampled_hit !== expected_hit ||
                sampled_miss !== expected_miss) begin
                $display("FAIL: addr=%h expected hit=%b miss=%b, got hit=%b miss=%b",
                         test_addr, expected_hit, expected_miss,
                         sampled_hit, sampled_miss);
                $fatal(1);
            end

            @(posedge clk);
            #1;

            if (expected_hit)
                expected_hits = expected_hits + 1;
            expected_accesses = expected_accesses + 1;

            if (hit_count !== expected_hits ||
                access_count !== expected_accesses) begin
                $display("FAIL: counter mismatch after addr=%h", test_addr);
                $display("Expected hits=%0d accesses=%0d; got hits=%0d accesses=%0d",
                         expected_hits, expected_accesses,
                         hit_count, access_count);
                $fatal(1);
            end

            $display("PASS: addr=%h sampled_hit=%b sampled_miss=%b | hit_count=%0d access_count=%0d",
                     test_addr, sampled_hit, sampled_miss,
                     hit_count, access_count);

            // Deassert access before the next request.
            @(negedge clk);
            access = 1'b0;
        end
    endtask

    task check_idle;
        begin
            @(negedge clk);
            access = 1'b0;
            addr   = 8'h00;

            @(posedge clk);
            #1;

            if (hit !== 1'b0 || miss !== 1'b0) begin
                $display("FAIL: hit/miss should be 0 when access=0");
                $fatal(1);
            end

            if (hit_count !== expected_hits ||
                access_count !== expected_accesses) begin
                $display("FAIL: counters changed while idle");
                $fatal(1);
            end

            $display("PASS: idle cycle leaves outputs and counters unchanged");
        end
    endtask

    task apply_reset;
        begin
            @(negedge clk);
            rst    = 1'b1;
            access = 1'b0;
            addr   = 8'h00;
            #1;

            if (hit_count !== 0 || access_count !== 0) begin
                $display("FAIL: asynchronous reset did not clear counters");
                $fatal(1);
            end

            @(negedge clk);
            rst = 1'b0;
            expected_hits     = 0;
            expected_accesses = 0;

            $display("PASS: reset cleared valid bits and counters");
        end
    endtask

    initial begin
        clk = 1'b0;
        rst = 1'b0;
        access = 1'b0;
        addr = 8'h00;
        expected_hits = 0;
        expected_accesses = 0;
        sampled_hit = 1'b0;
        sampled_miss = 1'b0;
	$dumpfile("sim/cache_test.vcd");
	$dumpvars(0, cache_tag_controller_tb);
        // Initial reset
        apply_reset();

        $display("");
    
    $display("----- BASIC AND CORNER-CASE TESTS -----");

        // 1. Address 00: empty cache, including a zero-valued tag -> miss.
        do_access(8'h00, 1'b0, 1'b1);

        // 2. Same address in same line -> hit.
        do_access(8'h00, 1'b1, 1'b0);

        // 3. Same tag but different index selects a different empty line -> miss.
        do_access(8'h01, 1'b0, 1'b1);

        // 4. Repeat address in line 1 -> hit.
        do_access(8'h01, 1'b1, 1'b0);

        // 5. Address 04 has the same index as 00 but a different tag -> miss.
        // It replaces the tag stored in line 0.
        do_access(8'h04, 1'b0, 1'b1);

        // 6. Repeat the replacement address -> hit.
        do_access(8'h04, 1'b1, 1'b0);

        // 7. Old address 00 was replaced by 04 -> miss.
        do_access(8'h00, 1'b0, 1'b1);

        // 8. Index 2 is independent and initially empty -> miss.
        do_access(8'h02, 1'b0, 1'b1);

        // 9. Address 00 was installed again in line 0 -> hit.
        do_access(8'h00, 1'b1, 1'b0);

        // 10. Line 1 should be unaffected by activity in line 0 and line 2.
        do_access(8'h01, 1'b1, 1'b0);

        // 11. Highest 8-bit address selects line 3 -> miss, then hit.
        do_access(8'hFF, 1'b0, 1'b1);
        do_access(8'hFF, 1'b1, 1'b0);

        // 12. No access: outputs low and counters unchanged.
        check_idle();

        $display("");
        $display("----- RESET DURING OPERATION -----");

        // Reset after several accesses. All valid bits and counters clear.
        apply_reset();

        // Previously stored address must miss after reset.
        do_access(8'h00, 1'b0, 1'b1);

        // It should hit after being installed again.
        do_access(8'h00, 1'b1, 1'b0);

        check_idle();

        $display("");
        $display("========================================");
        $display("ALL TESTS PASSED");
        $display("Final hit_count    = %0d", hit_count);
        $display("Final access_count = %0d", access_count);
        $display("========================================");

        $finish;
    end

endmodule
