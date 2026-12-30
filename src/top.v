module top(
    input clk,
    input rst,
    input [7:0] data_in,
    output [7:0] data_out
);

    // Internal wires
    wire [7:0] data_to_fifo;
    wire [7:0] fifo_data_out;

    wire w_enb;
    wire r_enb;

    wire full;
    wire empty;

    // Mod-A instantiation
    mod_a A1(
        .clk(clk),
        .rst(rst),
        .data_in(data_in),
        .data_out(data_to_fifo),
        .w_enb(w_enb)
    );

    // FIFO instantiation
    FIFO_8_8 F1(
        .clk(clk),
        .rst(rst),
        .w_enb(w_enb),
        .r_enb(r_enb),
        .d_in(data_to_fifo),
        .full(full),
        .empty(empty),
        .d_out(fifo_data_out)
    );

    // Mod-B instantiation
    mod_b B1(
        .clk(clk),
        .rst(rst),
        .empty(empty),
        .data_in(fifo_data_out),
        .data_out(data_out),
        .r_enb(r_enb)
    );

endmodule
