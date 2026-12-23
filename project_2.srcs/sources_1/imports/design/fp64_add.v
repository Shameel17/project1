`timescale 1ns/1ps

module fp64_addsub(
    input  wire        clk,
    input  wire [63:0] a,
    input  wire [63:0] b,
    input  wire        sub,
    input  wire        start,

    output reg  [63:0] result,
    output reg         valid_out
);

wire [63:0] ip_out;
wire ip_valid;

wire ar, br, opr;

reg [63:0] al, bl;
reg sub_l;

reg av, bv, opv;
reg busy;

initial begin
    valid_out = 0;
    result = 0;

    al = 0;
    bl = 0;
    sub_l = 0;

    av = 0;
    bv = 0;
    opv = 0;
    busy = 0;
end

always @(posedge clk) begin

    valid_out <= 0;

    // Accept a new operation
    if (start && !busy) begin

        al <= a;
        bl <= b;
        sub_l <= sub;

        av <= 1;
        bv <= 1;
        opv <= 1;

        busy <= 1;

    end

    // Input handshake
    if (av && ar)
        av <= 0;

    if (bv && br)
        bv <= 0;

    if (opv && opr)
        opv <= 0;

    // Receive floating-point result
    if (ip_valid) begin

        result <= ip_out;
        valid_out <= 1;
        busy <= 0;

    end

end

// Floating-point Add/Sub IP
floating_point_addsub u_ip (

    .aclk(clk),

    .s_axis_a_tvalid(av),
    .s_axis_a_tready(ar),
    .s_axis_a_tdata(al),

    .s_axis_b_tvalid(bv),
    .s_axis_b_tready(br),
    .s_axis_b_tdata(bl),

    .s_axis_operation_tvalid(opv),
    .s_axis_operation_tready(opr),
    .s_axis_operation_tdata({7'b0,sub_l}),

    .m_axis_result_tready(1'b1),
    .m_axis_result_tvalid(ip_valid),
    .m_axis_result_tdata(ip_out)

);

endmodule