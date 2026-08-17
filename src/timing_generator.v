module timing_generator(
    input wire clk,
    //input wire [7:0] pixel_8b,
    output wire de,
    output reg HSYNC = 1,
    output reg VSYNC = 1,
    output reg CTL0,
    output reg CTL1,
    output reg CTL2,
    output reg CTL3,
    output wire border,
    output wire [9:0] x,
    output wire [9:0] y,
    output wire frame_tick
);

// HORIZONTAL STATES
localparam H_SYNC          = 3'd0 ;
localparam H_BACKPORCH     = 3'd1 ;
localparam H_FRONTPORCH    = 3'd2 ;
localparam H_ADDR          = 3'd3 ;
localparam H_BORDER_LEFT   = 3'd4 ;
localparam H_BORDER_RIGHT  = 3'd5 ;
// VERTICAL STATES
localparam V_SYNC          = 3'd0 ;
localparam V_BACKPORCH     = 3'd1 ;
localparam V_FRONTPORCH    = 3'd2 ;
localparam V_ADDR          = 3'd3 ;
localparam V_BORDER_TOP    = 3'd4 ;
localparam V_BORDER_BOT    = 3'd5 ;


reg [2:0] h_state = H_ADDR;
reg [2:0] v_state = V_ADDR;
reg de_h = 0;
reg de_v = 0;

reg v_border = 0;
reg h_border = 0;


reg [9:0] pixel_counter = 10'd0;
reg [9:0] line_counter  = 10'd0;

assign x = (h_state == H_ADDR) ? pixel_counter : 10'd0;
assign y = (line_counter < 10'd480) ? line_counter : 10'd0;


assign de = de_h & de_v;

assign border = v_border | h_border;

assign frame_tick = (line_counter == 10'd524) && (pixel_counter == 10'd7) && (h_state == H_ADDR);

always @(posedge clk ) begin
    
    // HORIZONTAL FSM
    case (h_state)
        H_ADDR : begin
            pixel_counter <= pixel_counter + 10'd1;        
            de_h <= 1;
            HSYNC <= 1;
            if(pixel_counter == 639)
            begin
                pixel_counter <= 10'd0;
                h_state <= H_BORDER_RIGHT;
                de_h <= 1; 
            end
        end
        H_BORDER_RIGHT : begin
            pixel_counter <= pixel_counter + 10'd1;
            h_border <= 1;
            if(pixel_counter == 10'd7)
            begin
                pixel_counter <= 0;
                de_h <= 0;
                h_state <= H_FRONTPORCH;
                h_border <= 0;
            end
        end
        H_FRONTPORCH : begin
            pixel_counter <= pixel_counter + 10'd1;
            CTL0 <= 0;
            CTL1 <= 0;
            CTL2 <= 0;
            CTL3 <= 0;
            if(pixel_counter == 10'd7)
            begin
                h_state <= H_SYNC;
                pixel_counter <= 0;
            end
        end
        H_SYNC : begin
            pixel_counter <= pixel_counter + 10'd1;
            HSYNC <= 0;
            if(pixel_counter == 10'd95)
            begin
                pixel_counter <= 0;
                h_state <= H_BACKPORCH;
                HSYNC <= 1;
                

            end
        end
        H_BACKPORCH : begin
            pixel_counter <= pixel_counter + 10'd1;
            if(pixel_counter == 10'd39)
            begin
                pixel_counter <= 0;
                h_state <= H_BORDER_LEFT;
            end
        end
        H_BORDER_LEFT : begin
            pixel_counter <= pixel_counter + 10'd1;
            de_h <= 1;
            h_border <= 1;
            if(pixel_counter == 10'd7)
            begin
                pixel_counter <= 0;
                h_state <= H_ADDR;
                h_border <= 0;
                de_h <= 1;
                if(line_counter == 10'd524)
                begin
                    line_counter <= 0;
                end
                else begin
                line_counter <= line_counter + 10'd1;
                end                
            end
        end

        default: h_state <= H_ADDR;
    endcase

    // VERTICAL FSM

    case (v_state)
        V_ADDR : begin
            de_v <= 1;
            if(line_counter == 10'd480)
            begin
                de_v <= 1;
                v_state <= V_BORDER_BOT;
            end
        end
        V_BORDER_BOT : begin
            de_v <= 1;
            v_border <= 1;
            if(line_counter == 10'd488)
            begin
                de_v <= 0;
                v_state <= V_FRONTPORCH;
                v_border <= 0;
            end
        end 
        V_FRONTPORCH : begin
            if(line_counter == 10'd490)
            begin
                v_state <= V_SYNC;
                VSYNC <= 0;
            end
        end
        V_SYNC : begin
            VSYNC <= 0;
            if(line_counter == 10'd492)
            begin
                v_state <= V_BACKPORCH;
                VSYNC <= 1;
            end
        end
        V_BACKPORCH : begin
            if(line_counter == 10'd517)
            begin
                v_state <= V_BORDER_TOP;
                de_v <= 1;
                //line_counter <= 0;
            end
        end
        V_BORDER_TOP : begin
            de_v <= 1;
            v_border <= 1;
            if(line_counter == 10'd524)
            begin
                v_border <= 0;
                v_state <= V_ADDR;
                de_v <= 1;
            end
        end
        default: v_state <= V_ADDR;
    endcase



end
endmodule