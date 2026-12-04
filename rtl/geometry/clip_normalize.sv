module clip_normalize (
    input logic signed [31:0] x,
    input logic signed [31:0] y,
    input logic signed [31:0] z,
    input logic signed [31:0] w,
    input logic [5:0] cin,

    output logic signed [31:0] x_norm,
    output logic signed [31:0] y_norm,
    output logic signed [31:0] z_norm,
    output logic [31:0] inv_w,
    output logic [5:0] cout
);

    q16_inv u_inv (
        .w(w),
        .inv_w(inv_w)
    );
    assign cout = cin;

    q16_mult u_x (
        .a(x),
        .b(inv_w),
        .prod(x_norm)
    );
    q16_mult u_y (
        .a(y),
        .b(inv_w),
        .prod(y_norm)
    );
    q16_mult u_z (
        .a(z),
        .b(inv_w),
        .prod(z_norm)
    );

endmodule
