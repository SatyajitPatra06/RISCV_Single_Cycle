
//========================================================
// Owner   : Om Prakash Barik
// Version : 1.0
// Module  : MuxPC
// Modified: 2026-12-26, see CHANGES.md
//========================================================


module MuxPC(input logic         PCsrc,              //signal from controller
    input logic  [31:0] PCF,ALUResult,
    output logic [31:0] PC
);

always_comb

begin 
	case(PCsrc)
		1'b0 : PC = PCF;
		1'b1 : PC = {ALUResult[31:1], 1'b0};   //JALR must clear bit 0
		default: PC = PCF;
		endcase
	end
endmodule
