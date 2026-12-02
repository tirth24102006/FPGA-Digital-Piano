module outputencoder(seg7,led,key_in,rst,clk);
input [6:0] key_in;
input rst,clk;
output reg [6:0] seg7;
output reg [7:0] led;
always @(posedge clk) begin
        if(rst) begin
                seg7 <= 7'b1111111;
                led <= 8'b11111111;
        end else begin
                casez(key_in)
                        7'b0000000 : begin
                                seg7 <= 7'b1101111;
                                led <= 8'b00000001;
                        end 
                        7'b0000001 : begin
                                seg7 <= 7'b0000011;
                                led <= 8'b00000010;
                        end
                        7'b000001? : begin
                                seg7 <= 7'b1011101;
                                led <= 8'b00000100;
                        end
                        7'b00001?? : begin
                                seg7 <= 7'b1010111;
                                led <= 8'b00001000;
                        end
                        7'b0001??? : begin
                                seg7 <= 7'b0110011;
                                led <= 8'b00010000;
                        end
                        7'b001???? : begin
                                seg7 <= 7'b1110110;
                                led <= 8'b00100000;
                        end
                        7'b01????? : begin
                                seg7 <= 7'b1111110;
                                led <= 8'b01000000;
                        end
                        7'b1?????? : begin
                                seg7 <= 7'b1000011;
                                led <= 8'b10000000;
                        end
                        default : begin
                                seg7 <= 7'b0000000;
                                led <= 8'b00000000;
                        end
                endcase
        end
end
endmodule