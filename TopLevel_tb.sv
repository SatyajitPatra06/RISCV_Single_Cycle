//========================================================
// Owner   : Om Prakash Barik
// Version : 1.0
// Module  : TopLevel_tb
// Modified: 2026-12-26, see CHANGES.md
//========================================================
// Self-checking testbench.
//   default            runs instruction.txt (GCD of 19 and 69) and checks x10 = 1
//   +image=<file.hex>  loads a program into both memories and waits for a store
//                      to byte address 0x3000: 1 = pass, anything else = fail

module TopLevel_tb ();
    logic clk = 0, rst = 1;
    string image;
    integer cycles = 0;

    TopLevel TOPLevel (.clk(clk),.rst(rst));

    always #5 clk = ~clk;

    initial begin
        for (int i = 0; i < 4096; i++) begin
            TOPLevel.InstMem.inst_mem[i] = 32'h00000013;
            TOPLevel.Dmem.data_mem[i]    = 32'h0;
        end
        if ($value$plusargs("image=%s", image)) begin
            $readmemh(image, TOPLevel.InstMem.inst_mem);
            $readmemh(image, TOPLevel.Dmem.data_mem);
        end else begin
            image = "";
            $readmemh("instruction.txt", TOPLevel.InstMem.inst_mem);
        end
        repeat (2) @(negedge clk);
        #1 rst = 0;
    end

    always @(posedge clk) if (!rst) begin
        cycles <= cycles + 1;
        if (image != "" && !TOPLevel.cs && !TOPLevel.wr && TOPLevel.addr == 32'h3000) begin
            if (TOPLevel.data_wr == 1) $display("PASS %s (%0d cycles)", image, cycles);
            else $display("FAIL %s at test %0d", image, TOPLevel.data_wr >> 1);
            $finish;
        end
        if (image == "" && cycles == 100) begin
            if (TOPLevel.RegsiterFile.register_file[10] == 1 && TOPLevel.Dmem.data_mem[2] == 1)
                $display("PASS gcd(19, 69) = 1");
            else $display("FAIL gcd: x10 = %0d", TOPLevel.RegsiterFile.register_file[10]);
            $finish;
        end
        if (cycles == 100000) begin $display("FAIL %s: timeout", image); $finish; end
    end
endmodule
