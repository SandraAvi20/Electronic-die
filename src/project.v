`default_nettype none


module tt_um_DADO_ELECTRONICO (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);

    wire [2:0] numero;
    wire [6:0] led;


    DADO_CONTROL U1 (
        .clk(clk),
        .rst_n(rst_n),
        .boton(ui_in[0]),
        .numero(numero)
    );


    DECODIFICADOR_DADO U2 (
        .NUMERO(numero),
        .LED(led)
    );


    assign uo_out = {1'b0, led};

    assign uio_out = 8'b00000000;
    assign uio_oe  = 8'b00000000;

    // Señales de interfaz no utilizadas
    wire _unused = &{ena, ui_in[7:1], uio_in, 1'b0};

endmodule


module DADO_CONTROL #(
    parameter integer DEBOUNCE_CYCLES = 100000
)(
    input  wire       clk,
    input  wire       rst_n,
    input  wire       boton,
    output reg  [2:0] numero
);


    reg boton_meta;
    reg boton_sync;


    reg boton_estable;
    reg boton_anterior;
    reg [16:0] debounce_count;

    wire boton_pulsado;

    assign boton_pulsado = boton_estable & ~boton_anterior;


    reg [7:0] lfsr;
    wire feedback;

    assign feedback = lfsr[7] ^ lfsr[5] ^
                      lfsr[4] ^ lfsr[3];


    reg lanzando;

    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            boton_meta     <= 1'b0;
            boton_sync     <= 1'b0;
            boton_estable  <= 1'b0;
            boton_anterior <= 1'b0;

            debounce_count <= 17'd0;

            lfsr <= 8'hA5;

            numero  <= 3'b000;
            lanzando <= 1'b0;

        end else begin

            boton_meta <= boton;
            boton_sync <= boton_meta;

            boton_anterior <= boton_estable;

     
            if (boton_sync == boton_estable) begin

                debounce_count <= 17'd0;

            end else if (debounce_count == DEBOUNCE_CYCLES - 1) begin

                boton_estable <= boton_sync;
                debounce_count <= 17'd0;

            end else begin

                debounce_count <= debounce_count + 1'b1;

            end


            lfsr <= {lfsr[6:0], feedback};

            if (boton_pulsado && !lanzando) begin

                lanzando <= 1'b1;

            end


            else if (lanzando) begin

                if (lfsr[2:0] >= 3'b001 &&
                    lfsr[2:0] <= 3'b110) begin

                    numero <= lfsr[2:0];
                    lanzando <= 1'b0;

                end

            end

        end

    end

endmodule


module DECODIFICADOR_DADO (
    input  wire [2:0] NUMERO,
    output reg  [6:0] LED
);

    always @(*) begin

        case (NUMERO)

            3'b001: LED = 7'b0001000; // Cara 1

            3'b010: LED = 7'b1000001; // Cara 2

            3'b011: LED = 7'b1001001; // Cara 3

            3'b100: LED = 7'b1010101; // Cara 4

            3'b101: LED = 7'b1011101; // Cara 5

            3'b110: LED = 7'b1110111; // Cara 6

            default: LED = 7'b0000000;

        endcase

    end

endmodule
