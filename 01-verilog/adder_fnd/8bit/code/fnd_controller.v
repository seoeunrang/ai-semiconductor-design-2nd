`timescale 1ns / 1ps



module fnd_controller(  
    input clk,
    input rst,
    input [3:0] fnd_data,//9bit {c,s} c가 256을 넘어가는 값이니까 최상단으로 둠
    //input  [1:0] ds_sel,
    output [3:0] fnd_com,
    output [7:0] fnd_font

    );

    wire [3:0] w_ds1, w_ds10, w_ds100, w_ds1000, w_mux_out;
    // assign fnd_com = 4'b1110;
    wire [1:0] w_ds_sel;
    wire w_clk_800hz;

    clk_div_800hz U_clock_div_800hz (  // 모듈 이름, 인스턴스 이름
        .clk(clk),
        .reset(reset),
        .o_clk_800hz(w_clk_800hz)
    );

    counter_4 U_counter_4 (
        .clk   (w_clk_800hz),  // 여기도 바꾸기
        .reset (reset),
        .ds_sel(w_ds_sel)
    );

    decoder_2x4 U_DECODER_2X4 (
        .ds_sel (w_ds_sel),
        .fnd_com(fnd_com)
    );

    
    //digit_splitter U_DIGIT_SPLITTER (
    //    .dsin(fnd_data),
    //    .ds1(w_ds1),  // digit 1의 자리
    //    .ds10(w_ds10),  // digit 10의자리
    //    .ds100(w_ds100),  // digit 100의자리
    //    .ds1000(w_ds1000)  // digit 100의자리
    //); 

    //mux_4x1 U_MUX_4x1 (
    //    .sel(w_ds_sel),
    //    .in0(w_ds1),
    //    .in1(w_ds10),
    //    .in2(w_ds100),
    //    .in3(w_ds1000),
    //    .mux_out(w_mux_out) // assign도 가능 always도 가능 이걸 BCD로 연결
    //); 

        BCD_decoder U_bcd (
        .bin(fnd_data),
        .fnd_font(fnd_font)
    );

endmodule

module clk_div_800hz(
    input clk,
    input rst,
    output reg o_clk_800hz
);
    reg [ $clog2(5000_000)-1 : 0] counter;

    always @(posedge clk, posedge rst)begin
        if(rst)begin
            counter <= 0;
            o_clk_800hz <= 0;
        end else begin
            counter <= counter + 1;
            if(counter == 500_000 - 1) begin
                counter <= 0;
                o_clk_800hz <= ~o_clk_800hz;
            end
        end
    end

endmodule

module counter_4(
    input clk,
    input rst,
    output [1:0] ds_sel
);

    reg [1:0] counter;
    assign ds_sel = counter;

    always @ (posedge clk, posedge rst)begin
        if(rst) begin
            counter <= 0;
        end else begin
            counter <= counter + 1;
        end
    end

endmodule



module decoder_2x4(
    input [1:0] ds_sel,
    output reg [3:0] fnd_com
);

    always @(*)begin
        case(ds_sel)
        2'b00 : fnd_com = 4'b1110;
        2'b01 : fnd_com = 4'b1101; 
        2'b10 : fnd_com = 4'b1111;
        2'b11 : fnd_com = 4'b0111;
        endcase
    end

endmodule

//module mux_4x1(
//    input [1:0] sel,
//    input [3:0] in0,
//    input [3:0] in1,
//    input [3:0] in2,
//    input [3:0] in3,
//    output reg [3:0] mux_out    
//);
//
//    always @(*) begin
//        case(sel)
//            2'b00 : mux_out = in0;
//            2'b01 : mux_out = in1;
//            2'b10 : mux_out = in2;
//            2'b11 : mux_out = in3;
//        endcase
//    end
//
//endmodule
//
//module digit_splitter(
//    input  [3:0] dsin,
//    output [3:0] ds1,
//    output [3:0] ds10,
//    output [3:0] ds100,
//    output [3:0] ds1000
//);
//
//    assign ds1 = dsin % 10;
//    assign ds10 = (dsin/10) % 10;
//    assign ds100 = (dsin/100) % 10;
//    assign ds1000 = (dsin/1000) % 10;
//
//endmodule


module BCD_decoder(
    input      [3:0]  bin,
    output reg [15:0] fnd_font

    );

    always @ (*) begin
        case(bin)
            4'b0000 : fnd_font = 8'hC0;
            4'b0001 : fnd_font = 8'hF9;
            4'b0010 : fnd_font = 8'hA4;
            4'b0011 : fnd_font = 8'hB0;
            4'b0100 : fnd_font = 8'h99;
            4'b0101 : fnd_font = 8'h92;
            4'b0110 : fnd_font = 8'h82;
            4'b0111 : fnd_font = 8'hF8;
            4'b1000 : fnd_font = 8'h80;
            4'b1001 : fnd_font = 8'h90;
            4'b1010 : fnd_font = 8'h88;
            4'b1011 : fnd_font = 8'h83;
            4'b1100 : fnd_font = 8'hC6;
            4'b1101 : fnd_font = 8'hA1;
            4'b1110 : fnd_font = 8'h86;
            4'b1111 : fnd_font = 8'h8E;
            default : fnd_font = 8'hff;

        endcase

    end

endmodule
