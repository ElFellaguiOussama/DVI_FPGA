function square;
    input [9:0] x;
    input [9:0] y;
    input [9:0] x1;
    input [9:0] y1;
    input [9:0] size;

    begin
        square = ((x < x1 + size) && (x > x1)) && 
                 ((y > y1) && (y < y1 + size));
    end 
endfunction

function circle;
    input [9:0] x;
    input [9:0] y;
    input [9:0] center_x;
    input [9:0] center_y;
    input [9:0] chou3a3;

    reg signed [9:0] dx ;
    reg signed [9:0] dy;

    reg [21:0] distance_squared;
    reg [21:0] radius_squared;

    begin
        dx = $signed({1'b0 , x}) - $signed({1'b0 , center_x});
        dy = $signed({1'b0 , y}) - $signed({1'b0 , center_y});
        distance_squared = dx*dx + dy*dy;
        radius_squared = chou3a3 * chou3a3;

        circle = (distance_squared <= chou3a3);
    end
    
endfunction