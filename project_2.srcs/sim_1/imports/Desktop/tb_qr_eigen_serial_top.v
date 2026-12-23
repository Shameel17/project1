`timescale 1ns/1ps
// Testbench for qr_eigen_serial_top.
// Uses the same 6x6 symmetric tridiagonal matrix as tb_6x6_SYMMETRIC.
// Input and output bytes are transferred least-significant byte first.

module tb_qr_eigen_serial_top;

    localparam integer N = 6;
    localparam integer INPUT_BYTES  = N*N*8;       // 288 bytes
    localparam integer OUTPUT_BYTES = (3*N*N+2*N)*8; // 960 bytes

    reg clk, rst, start;
    reg [7:0] data_in;
    reg in_valid;
    wire in_ready;

    wire [7:0] data_out;
    wire out_valid;
    reg out_ready;
    wire done;

    reg [64*N*N-1:0] A_in;
    reg [OUTPUT_BYTES*8-1:0] result_buffer;

    real eig_val [0:N-1];
    real sig_val [0:N-1];
    real expected_eig [0:N-1];

    integer i;
    integer byte_index;
    integer errors;
    real diff_eig;
    real diff_sig;

    qr_eigen_serial_top #(.N(N)) dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .data_in(data_in),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .data_out(data_out),
        .out_valid(out_valid),
        .out_ready(out_ready),
        .done(done)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Absolute value for real-number comparisons.
    function real abs_real;
        input real value;
        begin
            if (value < 0.0)
                abs_real = -value;
            else
                abs_real = value;
        end
    endfunction

    initial begin
        rst = 1'b1;
        start = 1'b0;
        data_in = 8'h00;
        in_valid = 1'b0;
        out_ready = 1'b0;
        A_in = {(64*N*N){1'b0}};
        result_buffer = {(OUTPUT_BYTES*8){1'b0}};
        errors = 0;

        // Same 6x6 matrix as the original testbench, IEEE-754 double.
        A_in[   0+:64] = 64'h4014000000000000; //  5
        A_in[  64+:64] = 64'hBFF0000000000000; // -1
        A_in[ 128+:64] = 64'h0000000000000000; //  0
        A_in[ 192+:64] = 64'h0000000000000000;
        A_in[ 256+:64] = 64'h0000000000000000;
        A_in[ 320+:64] = 64'h0000000000000000;

        A_in[ 384+:64] = 64'hBFF0000000000000;
        A_in[ 448+:64] = 64'h4018000000000000; //  6
        A_in[ 512+:64] = 64'hBFF0000000000000;
        A_in[ 576+:64] = 64'h0000000000000000;
        A_in[ 640+:64] = 64'h0000000000000000;
        A_in[ 704+:64] = 64'h0000000000000000;

        A_in[ 768+:64] = 64'h0000000000000000;
        A_in[ 832+:64] = 64'hBFF0000000000000;
        A_in[ 896+:64] = 64'h401C000000000000; //  7
        A_in[ 960+:64] = 64'hBFF0000000000000;
        A_in[1024+:64] = 64'h0000000000000000;
        A_in[1088+:64] = 64'h0000000000000000;

        A_in[1152+:64] = 64'h0000000000000000;
        A_in[1216+:64] = 64'h0000000000000000;
        A_in[1280+:64] = 64'hBFF0000000000000;
        A_in[1344+:64] = 64'h4020000000000000; //  8
        A_in[1408+:64] = 64'hBFF0000000000000;
        A_in[1472+:64] = 64'h0000000000000000;

        A_in[1536+:64] = 64'h0000000000000000;
        A_in[1600+:64] = 64'h0000000000000000;
        A_in[1664+:64] = 64'h0000000000000000;
        A_in[1728+:64] = 64'hBFF0000000000000;
        A_in[1792+:64] = 64'h4022000000000000; //  9
        A_in[1856+:64] = 64'hBFF0000000000000;

        A_in[1920+:64] = 64'h0000000000000000;
        A_in[1984+:64] = 64'h0000000000000000;
        A_in[2048+:64] = 64'h0000000000000000;
        A_in[2112+:64] = 64'h0000000000000000;
        A_in[2176+:64] = 64'hBFF0000000000000;
        A_in[2240+:64] = 64'h4024000000000000; // 10

        // Reference values from the supplied original testbench.
        // Tolerance allows for the small numerical variation seen in
        // the existing floating-point QR simulation.
        expected_eig[0] = 10.7461931799;
        expected_eig[1] =  9.2105275883;
        expected_eig[2] =  8.0350936446;
        expected_eig[3] =  6.9649063554;
        expected_eig[4] =  5.7894724117;
        expected_eig[5] =  4.2538068201;

        repeat (5) @(posedge clk);
        @(negedge clk);
        rst = 1'b0;

        repeat (2) @(posedge clk);
        @(negedge clk);
        start = 1'b1;
        @(negedge clk);
        start = 1'b0;

        // Wait for the wrapper to enter its input-loading state.
        wait (in_ready === 1'b1);

        $display("Starting serial-wrapper test: 6x6 matrix, %0d input bytes",
                 INPUT_BYTES);

        // Send each 64-bit matrix element as eight LSB-first bytes.
        for (byte_index = 0; byte_index < INPUT_BYTES; byte_index = byte_index + 1) begin
            @(negedge clk);
            data_in = A_in[byte_index*8 +: 8];
            in_valid = 1'b1;
            @(negedge clk);
            in_valid = 1'b0;
        end

        $display("All %0d input bytes sent. Waiting for serial results...",
                 INPUT_BYTES);

        // Receive the complete result stream. Stream order is:
        // eigenvalues, V, sigma, U, SV; each 64-bit word LSB byte first.
        for (byte_index = 0; byte_index < OUTPUT_BYTES; byte_index = byte_index + 1) begin
            @(negedge clk);
            while (out_valid !== 1'b1)
                @(negedge clk);

            out_ready = 1'b1;
            result_buffer[byte_index*8 +: 8] = data_out;

            // This next rising edge accepts the current output byte.
            @(negedge clk);
            out_ready = 1'b0;
        end

        wait (done === 1'b1);
        $display("All %0d output bytes received.", OUTPUT_BYTES);

        // Eigenvalues occupy the first N 64-bit words.
        // Sigma follows eigenvalues and the N*N V-matrix words.
        for (i = 0; i < N; i = i + 1) begin
            eig_val[i] = $bitstoreal(result_buffer[i*64 +: 64]);
            sig_val[i] = $bitstoreal(
                result_buffer[(N + N*N)*64 + i*64 +: 64]
            );
        end

        $display("");
        $display("==============================================");
        $display(" SERIAL WRAPPER EVD RESULTS (6x6)");
        $display("==============================================");
        for (i = 0; i < N; i = i + 1) begin
            $display("lambda[%0d] = %16.10f", i, eig_val[i]);
            diff_eig = abs_real(eig_val[i] - expected_eig[i]);
            if (diff_eig > 1.0e-4) begin
                $display("ERROR: eigenvalue %0d differs from reference by %e",
                         i, diff_eig);
                errors = errors + 1;
            end
        end

        $display("");
        $display("==============================================");
        $display(" SERIAL WRAPPER SVD RESULTS (6x6)");
        $display("==============================================");
        for (i = 0; i < N; i = i + 1) begin
            $display("sigma[%0d]  = %16.10f", i, sig_val[i]);
            diff_sig = abs_real(sig_val[i] - expected_eig[i]);
            if (diff_sig > 1.0e-4) begin
                $display("ERROR: singular value %0d differs from reference by %e",
                         i, diff_sig);
                errors = errors + 1;
            end
        end

        $display("");
        if (errors == 0)
            $display("PASS: serial wrapper transferred all bytes and numerical checks passed.");
        else
            $display("FAIL: %0d numerical comparison(s) failed.", errors);

        #20;
        $finish;
    end

    // Prevent an indefinitely running simulation if a handshake stalls.
    initial begin
        #20000000;
        $display("TIMEOUT: serial-wrapper test did not complete.");
        $finish;
    end

endmodule
