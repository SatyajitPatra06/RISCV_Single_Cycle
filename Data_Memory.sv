//========================================================
// Owner   : Om Prakash Barik
// Version : 1.0
// Module  : Data_Memory
// Modified: 2026-12-26, see CHANGES.md
//========================================================


module Data_Memory #(
    parameter DEPTH = 4096    //words
)( 
    input  logic clk,rst,
    input  logic cs,wr,
    input  logic [3:0] mask,
    input  logic [31:0]  addr,data_wr,
    output logic [31:0] data_rd
);
    logic [31:0] data_mem [0:DEPTH-1];
    logic [$clog2(DEPTH)-1:0] index;   //word index: the address bus carries byte addresses
    assign index = addr[$clog2(DEPTH)+1:2]; 

//Asynchronous Data Memory Read for Load Operation
assign data_rd =((~cs) & (wr)) ? data_mem[index] : '0;

//Synchronous write 
always_ff @ ( posedge clk ) begin 
    if (cs==0 && wr==0) begin
        if ( mask[0] )  data_mem [index][7:0] <= data_wr [7:0];
        if ( mask[1] )  data_mem [index][15:8] <= data_wr [15:8];
        if ( mask[2] )  data_mem [index][23:16] <= data_wr [23:16];    
        if ( mask[3] )  data_mem [index][31:24] <= data_wr [31:24];
    end     
end
endmodule
