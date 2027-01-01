`timescale 1ns / 1ps



module tb_full_adder_8bit_fnd(  );

    reg [7:0] a,b;
    wire [3:0] fnd_com;
    wire [7:0] fnd_font;

    integer i,j;

    initial begin

        for( i = 0; i < 256; i = i + 1)begin
            for( j = 0; j < 256; j = j + 1)begin
                a = i;
                b = j;
                #10;
            end
        end

        $finish;

    end

    full_adder_8bit_fnd DUT(
    .clk(1'b0),
    .reset(1'b0),
    .a(a),
    .b(b),
    .ds_sel(2'b00),
    .fnd_com(fnd_com),
    .fnd_font(fnd_font)
    );

endmodule
