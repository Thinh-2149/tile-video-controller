module circuit (
    input wire clk, reset, scan_enable, tile_write,
    input wire [5:0] tile_address,
    input wire [2:0] tile_pattern,
    output reg [9:0] x, y,
    output wire active, hsync, vsync,
    output reg [11:0] rgb
);
    reg [2:0] tiles [0:47];
    integer index;
    wire [5:0] tile_index = (y / 10'd80)*6'd8 + (x / 10'd80);
    wire [2:0] px = (x % 10'd80) / 10'd10;
    wire [2:0] py = (y % 10'd80) / 10'd10;
    wire [3:0] dx = px<4 ? 4'd7-2*px : 2*px-4'd7;
    wire [3:0] dy = py<4 ? 4'd7-2*py : 2*py-4'd7;
    wire [3:0] diagonal = {1'b0,px}+{1'b0,py};
    assign active=x<640 && y<480;
    assign hsync=!(x>=656 && x<752);
    assign vsync=!(y>=490 && y<492);
    always @(posedge clk) begin
        if(reset) begin
            x<=0; y<=0;
            for(index=0;index<48;index=index+1) tiles[index]<=0;
        end else begin
            if(tile_write && tile_address<48) tiles[tile_address]<=tile_pattern;
            if(scan_enable) begin
                if(x==799) begin x<=0; y<=y==524?10'd0:y+10'd1; end
                else x<=x+10'd1;
            end
        end
    end
    always @* begin
        rgb=active?12'h123:12'h000;
        if(active) begin
            case(tiles[tile_index])
                1: if(!(px[1]^py[1])) rgb=12'h7ea;
                2: if(dx+dy<8) rgb=12'hfb6;
                3: if(diagonal[1:0]<2) rgb=12'h8bf;
                4: if(px==py || diagonal==7) rgb=12'hfac;
                default: ;
            endcase
        end
    end
endmodule
