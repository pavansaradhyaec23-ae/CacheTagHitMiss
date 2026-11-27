// 4-line direct-mapped cache tag controller
// Address format: [7:2] = 6-bit tag, [1:0] = 2-bit index
// Tag/valid-bit controller only: no cache data array or memory interface.

module cache_tag_controller (
    input  wire        clk,
    input  wire        rst,          // Active-high asynchronous reset
    input  wire        access,       // Assert for one cache access
    input  wire [7:0]  addr,

    output wire        hit,
    output wire        miss,
    output reg  [31:0] hit_count,
    output reg  [31:0] access_count
);

    reg [5:0] tag_array [0:3];
    reg [3:0] valid;

    wire [1:0] index;
    wire [5:0] requested_tag;

    assign index         = addr[1:0];
    assign requested_tag = addr[7:2];

    // Combinational tag lookup. These outputs describe the current request
    // before the active clock edge updates the cache state.
    assign hit  = access && valid[index] &&
                  (tag_array[index] == requested_tag);
    assign miss = access && !hit;

    integer i;

    // State and counters update on the rising clock edge.
    // A miss allocates/replaces the tag in the selected cache line.
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            valid        <= 4'b0000;
            hit_count    <= 32'd0;
            access_count <= 32'd0;

            for (i = 0; i < 4; i = i + 1)
                tag_array[i] <= 6'd0;
        end
        else if (access) begin
            access_count <= access_count + 1'b1;

            if (hit) begin
                hit_count <= hit_count + 1'b1;
            end
            else begin
                tag_array[index] <= requested_tag;
                valid[index]     <= 1'b1;
            end
        end
    end

endmodule

