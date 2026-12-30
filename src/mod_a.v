module mod_a(input clk,rst,input [7:0]data_in,output reg [7:0] data_out   ,output reg w_enb);
  always@(posedge clk)
    begin
      if(rst) begin
        data_out <= 0;
        w_enb <= 0;
      end
      else begin 
        w_enb <= 1;
        data_out <= data_in;
      end
    end
endmodule
