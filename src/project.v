/*
 * CacheTagHitMiss
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_pavansaradhyaec23_cachetaghitmiss (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);

    wire hit;
    wire miss;
    wire [31:0] hit_count;
    wire [31:0] access_count;

    wire access;
    wire count_select;

    assign access       = uio_in[0];
    assign count_select = uio_in[1];

    cache_tag_controller cache_inst (
        .clk(clk),
        .rst(~rst_n),
        .access(access),
        .addr(ui_in),
        .hit(hit),
        .miss(miss),
        .hit_count(hit_count),
        .access_count(access_count)
    );

    assign uo_out[0]   = hit;
    assign uo_out[1]   = miss;
    assign uo_out[7:2] = count_select
                        ? access_count[5:0]
                        : hit_count[5:0];

    assign uio_out = 8'b0;
    assign uio_oe  = 8'b0;

    wire _unused = &{ena, uio_in[7:2], 1'b0};

endmodule

`default_nettype wire
