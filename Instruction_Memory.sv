module Instruction_Memory #(
    parameter DEPTH = 4096    //words
)(
    input  logic [31:0] Addr,
    output logic [31:0] Inst
);
    logic [31:0] inst_mem [0:DEPTH-1];

    assign Inst = inst_mem[Addr[$clog2(DEPTH)+1:2]];
endmodule
