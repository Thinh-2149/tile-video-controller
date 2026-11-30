module test;
    reg clk=0,reset=1,scan_enable=0,tile_write=0;
    reg [5:0] tile_address=0;
    reg [2:0] tile_pattern=1;
    wire [9:0] x,y;
    wire active,hsync,vsync;
    wire [11:0] rgb;
    circuit dut(.*);
    always #5 clk=~clk;
    task tick; begin @(posedge clk); #1; end endtask
    integer column,row,visible=0;
    initial begin
        $dumpfile("trace.vcd"); $dumpvars(0,test);
        tick; reset=0; tile_write=1; tick; tile_write=0;
        if(rgb!==12'h7ea) $fatal(1,"tile pixel");
        scan_enable=1;
        for(row=0;row<525;row=row+1) for(column=0;column<800;column=column+1) begin
            if(x!==column || y!==row || active!==(column<640 && row<480)
                || hsync!==!(column>=656 && column<752) || vsync!==!(row>=490 && row<492))
                $fatal(1,"timing %d %d",column,row);
            if(active) visible=visible+1;
            else if(rgb!==0) $fatal(1,"blank pixel");
            if(column==795 && row==1) $dumpoff;
            tick;
        end
        if(x!==0 || y!==0 || visible!=307200) $fatal(1,"frame length");
        $display("PASS full video frame"); $finish;
    end
endmodule
