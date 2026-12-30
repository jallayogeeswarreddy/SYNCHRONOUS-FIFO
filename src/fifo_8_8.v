module FIFO_8_8(
  input clk,rst,w_enb,r_enb,
  input [7:0] d_in,
  output  full,empty,
  output reg [7:0] d_out);
  reg [7:0] mem[7:0];
  reg [3:0] w_ptr = 0;
  reg [3:0] r_ptr = 0;
  
  integer i;
  always@(posedge clk)
    begin
      if(rst) begin
        {w_ptr,r_ptr} <= 8'b00000000;
        d_out <= 8'b00000000;
        for(i=0;i<8;i=i+1) mem[i] <= 0;
      end
      else begin
        if(w_enb && full == 0) begin
          mem[w_ptr[2:0]] <= d_in;
          w_ptr <= w_ptr+ 1'b1;
        end
        if(r_enb && empty == 0) begin
          d_out <= mem[r_ptr[2:0]];
          r_ptr <= r_ptr + 1'b1;
        end
      end
    end
  assign full = (w_ptr[3]!= r_ptr[3])&& (w_ptr[2:0] == r_ptr[2:0]);
  assign empty = (w_ptr == r_ptr);
endmodule    

