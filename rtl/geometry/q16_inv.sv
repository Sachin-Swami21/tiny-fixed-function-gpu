module q16_inv (

    //input is w. output is 1/w
    input logic signed [31:0] w,

    output logic [31:0] inv_w
);

    localparam logic [63:0] wide = 2 ** 32;
    assign inv_w = wide / w;

endmodule
