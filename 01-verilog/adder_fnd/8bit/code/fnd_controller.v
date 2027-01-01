`timescale 1ns / 1ps




module fnd_controller (
    input clk,
    input reset,
    input [1:0] ds_sel,
    input [8:0] fnd_data,//9bit {c,s} c가 256을 넘어가는 값이니까 최상단으로 둠
    output [3:0] fnd_com,
    output [7:0] fnd_font

);
    wire [3:0] w_ds1, w_ds10, w_ds100, w_ds1000, w_mux_out;
    // assign fnd_com = 4'b1110;
    wire [1:0] w_ds_sel;
    wire w_clk_800hz;

    clock_div_800hz U_clock_div_800hz ( 
        .clk(clk),
        .reset(reset),
        .o_clk_800hz(w_clk_800hz)
    );

    counter_4 U_counter_4 (
        .clk   (w_clk_800hz), 
        .reset (reset),
        .ds_sel(w_ds_sel)
    );

    decoder_2x4 U_DECODER_2X4 (
        .ds_sel (ds_sel),
        .fnd_com(fnd_com)
    );

    digit_splitter U_DIGIT_SPLITTER (
        .dsin(fnd_data),
        .ds1(w_ds1),  // digit 1의 자리
        .ds10(w_ds10),  // digit 10의자리
        .ds100(w_ds100),  // digit 100의자리
        .ds1000(w_ds1000)  // digit 1000의자리

    );

    mux_4x1 U_MUX_4x1 (
        .sel(ds_sel),
        .in0(w_ds1),
        .in1(w_ds10),
        .in2(w_ds100),
        .in3(w_ds1000),
        .mux_out(w_mux_out) // assign도 가능 always도 가능 이걸 BCD로 연결
    );

    bcd U_bcd (
        .bin(w_mux_out),
        .fnd_font(fnd_font)
    );

endmodule

module clock_div_800hz (  
    input      clk,
    input      reset,
    output reg o_clk_800hz  
);

reg [$clog2(62_500)-1:0] counter_reg;  

    always @(posedge clk, posedge reset) begin
        if (reset) begin
            counter_reg <= 0;
            o_clk_800hz <= 1'b0;
        end else begin

            counter_reg <= counter_reg + 1;
            if (counter_reg == (62_500 - 1)) begin     
                counter_reg <= 0;
                o_clk_800hz <= ~o_clk_800hz;  // 토글 
            end
        end
    end

endmodule

module counter_4 (
    input clk,
    input reset,
    output [1:0] ds_sel

);

    reg [1:0] counter_reg;

    assign ds_sel = counter_reg;

    always @(posedge clk, posedge reset) begin
        if (reset) begin
            // reset : 1'b1
            counter_reg <= 2'b0;
        end else begin
            // reset : 1'b0 ->  operation
            counter_reg <= counter_reg + 1;
        end


    end


endmodule

module decoder_2x4 (
    input [1:0] ds_sel,
    output reg [3:0] fnd_com

);
    always @(ds_sel) begin
        case (ds_sel)
            2'b00: fnd_com = 4'b1110;
            2'b01: fnd_com = 4'b1101;
            2'b10: fnd_com = 4'b1011;
            2'b11: fnd_com = 4'b0111;
            default:
            fnd_com = 4'b1111;  // 다 끄는 것을 기본 타임으로 해
        endcase
    end


endmodule

module mux_4x1 (
    input [1:0] sel,
    input [3:0] in0,
    input [3:0] in1,
    input [3:0] in2,
    input [3:0] in3,
    output reg [3:0] mux_out  // assign도 가능 always도 가능
);

    always @(*)begin // *로 쓰면 여기서 쓸 모든 입력을 넣어줌 ,  * : all input, sensitivity list
        case(sel)    // always는 항상 출력 값이 reg로 되어야 해 따라서 output 에 reg로 바꿔줘야해
            2'b00: mux_out = in0;
            2'b01: mux_out = in1;
            2'b10: mux_out = in2;
            2'b11: mux_out = in3;
        endcase
    end

endmodule

module digit_splitter (
    input  [8:0] dsin,
    output [3:0] ds1,    // digit 1의 자리
    output [3:0] ds10,   // digit 10의자리
    output [3:0] ds100,  // digit 100의자리
    output [3:0] ds1000  // digit 1000의자리

);

    assign ds1 = dsin % 10;  // 나머지 연산자 % => 1의 자리
    assign ds10 = (dsin/10) % 10; // 나머지 연산자 %, digit 10 , 100으로 나누면 안됨 99가 나올 수 있으니
    assign ds100 = (dsin / 100) % 10;  // 나머지 연산자 %, digit 100
    assign ds1000 = (dsin / 1000) % 10;  // 나머지 연산자 %, digit 1000


endmodule

module bcd (
    input [3:0] bin,
    output reg [7:0] fnd_font
);
    //항상 이벤트(감시) 이벤트(대상 bin : 값이 변화하면 begin end 실행, 주의!:이 조건에 입력 대상은 모두다 감시 대상에 넣어라)
    // ( ) 감시대항 : Sensitivity llist 빠지면 안됨 , * : 모든 입력 감시 (여러개일 때 , or 사용하면 됨)
    always @(bin) begin /* behavior , if or case 이용하여 조건 확인
                            if else, case, for문 다 always에서만 쓸 수 이써 */
        case (bin)
            4'b0000: fnd_font = 8'hc0;
            4'b0001: fnd_font = 8'hf9;
            4'b0010: fnd_font = 8'ha4;
            4'b0011: fnd_font = 8'hb0;
            4'b0100: fnd_font = 8'h99;
            4'b0101: fnd_font = 8'h92;
            4'b0110: fnd_font = 8'h82;
            4'b0111: fnd_font = 8'hf8;
            4'b1000: fnd_font = 8'h80;
            4'b1001: fnd_font = 8'h90;
            4'b1010: fnd_font = 8'h88;
            4'b1011: fnd_font = 8'h83;
            4'b1100: fnd_font = 8'hc6;
            4'b1101: fnd_font = 8'ha1;
            4'b1110: fnd_font = 8'h86;
            4'b1111: fnd_font = 8'h8e;
            default: fnd_font = 8'hff;

        endcase
    end

endmodule
