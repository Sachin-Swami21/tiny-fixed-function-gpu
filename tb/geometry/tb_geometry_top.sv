`timescale 1ns / 1ps

module tb_geometry_top;
    import geometry_pkg::*;
    import gpu_pkg::*;
    localparam int ONE = 65536;   // 1.0 in Q16.16
    localparam int TWO = 2 * ONE; // 2.0 in Q16.16
    localparam int ZERO = 0;      // 0.0 in Q16.16
    raster_command_t result;

    logic clock = 0;
    logic reset = 1;
    always #5 clock = ~clock;

    stream_if #(.DATA_T(xyzw_vector_t)) src ();   // one vertex
    stream_if #(.DATA_T(raster_command_t)) dst ();   // one raster command

    logic frame_end_ready;              // output we don't use

    geometry_top dut (
        .clock(clock),
        .reset(reset),
        .preprocess_in(src),
        .geometry_out(dst),
        .frame_end_valid(1'b0),
        .frame_end_ready(frame_end_ready),
        .ctrl(2'b00),
        .identity_matrix(PROJ_MATRIX),
        .rot_matrix('0),
        .trans_matrix('0),
        .comp_matrix('0)
    );
    task automatic send_vertex(input xyzw_vector_t vertex);
        while (!src.ready) @(negedge clock);
        src.valid = 1;
        src.data = vertex;
        @(negedge clock);
        src.valid = 0;
    endtask

    initial begin
        xyzw_vector_t v0 = '{x: -ONE, y: -ONE, z: -TWO, w: ONE, color: 12'hf00};
        real x, y, z, w;

        real x_clip, y_clip;
        real xn, yn;
        int x_screen, y_screen;
        int inv_w;

        src.valid = 0;
        dst.ready = 1;

        x = real'(v0.x) / 65536.0;
        y = real'(v0.y) / 65536.0;
        z = real'(v0.z) / 65536.0;

        x_clip = 0.75 * x;
        y_clip = y;
        w = -z;
        xn = x_clip / w;
        yn = y_clip / w;
        x_screen = (((xn + 1) * 319 * 16) / 2);
        y_screen = (((1 - yn) * 239 * 16) / 2);
        inv_w = 65536 / w;

        $display("expected: x = %0d, y = %0d, inv_w = %0d", x_screen, y_screen, inv_w);

        repeat (3) @(negedge clock);
        reset = 0;
        repeat (3) @(negedge clock);
        send_vertex('{x: -ONE, y: -ONE, z: -TWO, w: ONE, color: 12'hf00}); // v0
        send_vertex('{x:  ONE, y: -ONE, z: -TWO, w: ONE, color: 12'h0f0}); // v1
        send_vertex('{x:  ZERO, y:  ONE, z: -TWO, w: ONE, color: 12'h00f}); // v2
        while (!dst.valid) @(negedge clock);
        result = dst.data;
        $display("x = %0d, y = %0d, inv_w = %0d", result.triangle.v0.x, result.triangle.v0.y, result.triangle.v0.inv_w);

        if (result.triangle.v0.x !== x_screen || result.triangle.v0.y !== y_screen || result.triangle.v0.inv_w !== inv_w || result.triangle.v0.color !== v0.color) begin
            $fatal(1, "Test failed: v0 expected (%0d, %0d, %0d, %h), got (%0d, %0d, %0d, %h)", x_screen, y_screen, inv_w, v0.color, result.triangle.v0.x, result.triangle.v0.y, result.triangle.v0.inv_w, result.triangle.v0.color);
        end else begin
            $display("Test passed: v0 is correct");
        end
        $finish;
    end


endmodule