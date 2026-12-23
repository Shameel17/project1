
`timescale 1ns/1ps

module qr_eigen_serial_top #(parameter integer N = 6) (
    input  wire       clk,
    input  wire       rst,
    input  wire       start,

    input  wire [7:0] data_in,
    input  wire       in_valid,
    output wire       in_ready,

    output wire [7:0] data_out,
    output wire       out_valid,
    input  wire       out_ready,
    output wire       done
);

    localparam integer MATRIX_WORDS = N*N;
    localparam integer INPUT_BYTES  = MATRIX_WORDS*8;

    localparam integer RESULT_WORDS = 3*N*N + 2*N;
    localparam integer OUTPUT_BYTES = RESULT_WORDS*8;

    localparam integer IN_COUNT_W =
        (INPUT_BYTES <= 1) ? 1 : $clog2(INPUT_BYTES);

    localparam integer OUT_COUNT_W =
        (OUTPUT_BYTES <= 1) ? 1 : $clog2(OUTPUT_BYTES);

    localparam [2:0]
        IDLE       = 3'd0,
        LOAD       = 3'd1,
        START_CORE = 3'd2,
        WAIT_CORE  = 3'd3,
        SEND       = 3'd4,
        FINISHED   = 3'd5;

    reg [2:0] state;

    reg [IN_COUNT_W-1:0]  in_byte_count;
    reg [OUT_COUNT_W-1:0] out_byte_count;

    reg [64*MATRIX_WORDS-1:0] matrix_buffer;

    reg core_start;

    wire [64*N-1:0]   eigenvalues_core;
    wire [64*N*N-1:0] V_core;
    wire [64*N-1:0]   sigma_core;
    wire [64*N*N-1:0] U_core;
    wire [64*N*N-1:0] SV_core;

    wire core_done;

    // QR Eigenvalue Decomposition and SVD core
    qr_eigen_top #(.N(N)) u_core (
        .clk(clk),
        .rst(rst),
        .start(core_start),
        .A_in(matrix_buffer),
        .eigenvalues(eigenvalues_core),
        .V_flat(V_core),
        .sigma_flat(sigma_core),
        .U_flat(U_core),
        .SV_flat(SV_core),
        .done(core_done)
    );

    // Output order:
    // Eigenvalues -> V -> Sigma -> U -> SV
    wire [64*RESULT_WORDS-1:0] result_bus;

    assign result_bus = {
        SV_core,
        U_core,
        sigma_core,
        V_core,
        eigenvalues_core
    };

    // Serial interface control
    assign in_ready  = (state == LOAD);
    assign out_valid = (state == SEND);
    assign done      = (state == FINISHED);

    // Transmit one byte at a time, least-significant byte first.
    assign data_out = result_bus[out_byte_count*8 +: 8];

    always @(posedge clk or posedge rst) begin

        if (rst) begin

            state          <= IDLE;
            in_byte_count  <= 0;
            out_byte_count <= 0;
            matrix_buffer  <= 0;
            core_start     <= 0;

        end else begin

            core_start <= 0;

            case (state)

                IDLE: begin

                    if (start) begin

                        in_byte_count  <= 0;
                        out_byte_count <= 0;
                        matrix_buffer  <= 0;

                        state <= LOAD;

                    end

                end

                LOAD: begin

                    if (in_valid && in_ready) begin

                        matrix_buffer[in_byte_count*8 +: 8]
                            <= data_in;

                        if (in_byte_count == INPUT_BYTES-1) begin

                            state <= START_CORE;

                        end else begin

                            in_byte_count <= in_byte_count + 1'b1;

                        end

                    end

                end

                START_CORE: begin

                    core_start <= 1'b1;
                    state <= WAIT_CORE;

                end

                WAIT_CORE: begin

                    if (core_done) begin

                        out_byte_count <= 0;
                        state <= SEND;

                    end

                end

                SEND: begin

                    if (out_valid && out_ready) begin

                        if (out_byte_count == OUTPUT_BYTES-1) begin

                            state <= FINISHED;

                        end else begin

                            out_byte_count <= out_byte_count + 1'b1;

                        end

                    end

                end

                FINISHED: begin

                    state <= FINISHED;

                end

                default: begin

                    state <= IDLE;

                end

            endcase

        end

    end

endmodule
