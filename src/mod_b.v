module mod_b(input clk,rst,empty,input [7:0] data_in,output [7:0] data_out,output reg r_enb);
  parameter idle = 2'b00;
  parameter s1 = 2'b01;
  parameter data_state = 2'b10;
  reg [1:0] ps,ns;
  assign data_out = data_in;
  always@(posedge clk)
    begin
      if(rst)
        ps <= idle;
      else
        ps <= ns;
    end
  always@(*)
    begin
      case(ps)
        idle : begin
                ns = s1;
                r_enb = 0;
               end
        s1 : begin
             ns = data_state;
             r_enb = 0;
             end
        data_state : begin
                      ns = idle;
                      r_enb = !empty ;
                     end
        default : begin
                  ns = idle;
                  r_enb = 0;
                  end
      endcase
     end
endmodule
