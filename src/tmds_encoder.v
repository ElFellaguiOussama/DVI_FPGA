module tmds_encoder (
    input wire clk,
    input wire [7:0] pixel_8b,
    output reg [9:0] data_10b,
    input wire de,
    input wire C0,
    input wire C1
);

reg [9:0] encoded = 0 ;
reg signed [4:0] disparity = 0;
reg signed [4:0] next_disparity = 0;
reg [3:0] ones_d = 0 ;
reg [3:0] ones_q = 0 ;
reg [8:0] q_m = 0;
reg [9:0] q_out = 0;

always @(*) begin
    ones_d =  pixel_8b[0] + pixel_8b[1] + pixel_8b[2] + pixel_8b[3] +
            pixel_8b[4] + pixel_8b[5] + pixel_8b[6] + pixel_8b[7];

    if(ones_d > 4 || (ones_d == 4'd4 && pixel_8b[0] == 0)) //XNOR
    begin
        q_m[0] = pixel_8b[0];
        q_m[1] = ~(q_m[0] ^ pixel_8b[1]);
        q_m[2] = ~(q_m[1] ^ pixel_8b[2]);
        q_m[3] = ~(q_m[2] ^ pixel_8b[3]);
        q_m[4] = ~(q_m[3] ^ pixel_8b[4]);
        q_m[5] = ~(q_m[4] ^ pixel_8b[5]);
        q_m[6] = ~(q_m[5] ^ pixel_8b[6]);
        q_m[7] = ~(q_m[6] ^ pixel_8b[7]);
        q_m[8] = 0;
    end
    else begin  //XOR
        q_m[0] = pixel_8b[0];
        q_m[1] = q_m[0] ^ pixel_8b[1];
        q_m[2] = q_m[1] ^ pixel_8b[2];
        q_m[3] = q_m[2] ^ pixel_8b[3];
        q_m[4] = q_m[3] ^ pixel_8b[4];
        q_m[5] = q_m[4] ^ pixel_8b[5];
        q_m[6] = q_m[5] ^ pixel_8b[6];
        q_m[7] = q_m[6] ^ pixel_8b[7];
        q_m[8] = 9'b1;      
    end
    ones_q =  q_m[0] + q_m[1] + q_m[2] + q_m[3] +
            q_m[4] + q_m[5] + q_m[6] + q_m[7];

    if (de == 1)
    begin
        if(disparity == 0 || (ones_q == 8 - ones_q))
        begin
            q_out[9] = ~q_m[8];
            q_out[8] = q_m[8];
            q_out[7:0] = (q_m[8] ? q_m[7:0] : ~q_m[7:0]);
            if(q_m[8] == 0)
            begin
                next_disparity = disparity + ((8-ones_q) - ones_q);
            end
            else begin
                next_disparity = disparity + (ones_q - (8-ones_q));
            end
        end
        else begin
            if((disparity > 0 && (ones_q > 8-ones_q)) ||
               (disparity < 0 && (8-ones_q > ones_q)))
               begin
                q_out[9]   =  1;
                q_out[8]   =  q_m[8];
                q_out[7:0] = ~q_m[7:0];
                next_disparity = disparity + 2*(q_m[8]) + (8-ones_q - ones_q);
               end
               else begin
                q_out[9] = 0;
                q_out[8] = q_m[8];
                q_out[7:0] = q_m[7:0];
                next_disparity = disparity - (2*(~q_m[8])) + (ones_q - (8 - ones_q));
               end
        end


    end
    else begin
        next_disparity = 0;
        case ({C1, C0})
            2'b00 : q_out = 10'b1101010100;
            2'b01 : q_out = 10'b0010101011;
            2'b10 : q_out = 10'b0101010100;
            2'b11 : q_out = 10'b1010101011;
        endcase
    end

end

always @(posedge clk ) begin
    disparity <= next_disparity;
    data_10b <= q_out;
end
endmodule