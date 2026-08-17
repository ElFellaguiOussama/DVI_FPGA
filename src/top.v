module top (
    input wire clk,
    output wire DVI_DATA0_P,
    output wire DVI_DATA0_N,

    output wire DVI_DATA1_P,
    output wire DVI_DATA1_N,

    output wire DVI_DATA2_P,
    output wire DVI_DATA2_N,

    output wire DVI_CLK_P,
    output wire DVI_CLK_N
);


wire clk_125m ;
wire tmds_clock;
wire [9:0] tmds_blue;
wire [9:0] tmds_green;
wire [9:0] tmds_red;
wire de;
wire HSYNC;
wire VSYNC;
wire CTL0;
wire CTL1;
wire CTL2;
wire CTL3;
wire border;
wire [7:0] blue;
wire [7:0] green;
wire [7:0] red;
wire red_serial;
wire green_serial;
wire blue_serial;
wire [9:0] x;
wire [9:0] y;
wire frame_tick;





Gowin_rPLL High_pll (
    .clkin(clk),
    .clkout(clk_125m)
);


Gowin_CLKDIV clkdiv_25m (
    .clkout(tmds_clock),
    .hclkin(clk_125m),
    .resetn(1'b1)
);

tmds_encoder encoder_blue (
    .clk (tmds_clock),
    .pixel_8b (blue),
    .de(de),
    .C0(HSYNC),
    .C1(VSYNC),
    .data_10b(tmds_blue)
);

tmds_encoder encoder_green (
    .clk (tmds_clock),
    .pixel_8b (green),
    .de(de),
    .C0(1'b0),
    .C1(1'b0),
    .data_10b(tmds_green)
);

tmds_encoder encoder_red (
    .clk (tmds_clock),
    .pixel_8b (red),
    .de(de),
    .C0(1'b0),
    .C1(1'b0),
    .data_10b(tmds_red)
);

timing_generator tmds_timing(
    .clk (tmds_clock),
    .de (de),
    .HSYNC(HSYNC),
    .VSYNC(VSYNC),
    .CTL0(CTL0),
    .CTL1(CTL1),
    .CTL2(CTL2),
    .CTL3(CTL3),
    .border(border),
    .x(x),
    .y(y),
    .frame_tick(frame_tick)
);

pixel_generator px_gen(
    .clk(tmds_clock),
    .border(border),
    .green(green),
    .blue(blue),
    .red(red),
    .x(x),
    .y(y),
    .frame_tick(frame_tick)
);

OSER10 red_serializer(
    .Q   (red_serial),
    .D0  (tmds_red[0]),
    .D1  (tmds_red[1]),
    .D2  (tmds_red[2]),
    .D3  (tmds_red[3]),
    .D4  (tmds_red[4]),
    .D5  (tmds_red[5]),
    .D6  (tmds_red[6]),
    .D7  (tmds_red[7]),
    .D8  (tmds_red[8]),
    .D9  (tmds_red[9]),
    .PCLK(tmds_clock),
    .FCLK(clk_125m),
    .RESET(1'b0)
);

OSER10 blue_serializer(
    .Q   (blue_serial),
    .D0  (tmds_blue[0]),
    .D1  (tmds_blue[1]),
    .D2  (tmds_blue[2]),
    .D3  (tmds_blue[3]),
    .D4  (tmds_blue[4]),
    .D5  (tmds_blue[5]),
    .D6  (tmds_blue[6]),
    .D7  (tmds_blue[7]),
    .D8  (tmds_blue[8]),
    .D9  (tmds_blue[9]),
    .PCLK(tmds_clock),
    .FCLK(clk_125m),
    .RESET(1'b0)
);

OSER10 green_serializer(
    .Q   (green_serial),
    .D0  (tmds_green[0]),
    .D1  (tmds_green[1]),
    .D2  (tmds_green[2]),
    .D3  (tmds_green[3]),
    .D4  (tmds_green[4]),
    .D5  (tmds_green[5]),
    .D6  (tmds_green[6]),
    .D7  (tmds_green[7]),
    .D8  (tmds_green[8]),
    .D9  (tmds_green[9]),
    .PCLK(tmds_clock),
    .FCLK(clk_125m),
    .RESET(1'b0)
);

TLVDS_OBUF blue_lvds( 
    .I (blue_serial),
    .O (DVI_DATA0_P),
    .OB(DVI_DATA0_N)
);
TLVDS_OBUF green_lvds( 
    .I (green_serial),
    .O (DVI_DATA1_P),
    .OB(DVI_DATA1_N)
);
TLVDS_OBUF red_lvds( 
    .I (red_serial),
    .O (DVI_DATA2_P),
    .OB(DVI_DATA2_N)
);
TLVDS_OBUF clock_lvds( 
    .I (tmds_clock),
    .O (DVI_CLK_P),
    .OB(DVI_CLK_N)
);
endmodule