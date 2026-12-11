// Shared steps for "an illegal access has no side effect" tests (F5, F6).
// The baseline is chosen so that a stray write of 32'hFFFF_FFFF changes
// every writable location, and the read-back then exposes it.
class m1_addr_err_base_seq extends apb_base_seq;
    `uvm_object_utils(m1_addr_err_base_seq)

    function new(string name = "m1_addr_err_base_seq");
        super.new(name);
    endfunction

    task write_baseline();
        write(12'h000, 32'h0);    // CTRL
        write(12'h004, 32'h0);    // CFG
        write(12'h00C, 32'h0);    // IRQ_EN
        write(12'h014, 32'h0);    // PKT_LEN_EXP
        for(int i = 0; i < 8; i++)begin
            write(12'h040 + (i*4), 32'h1111_1111 * (i+1));    // PKT_MEM
        end
    endtask

    task read_back_all();
        for(int i = 0; i < 11; i++)begin
            read(i*4);                // all CSRs
        end
        for(int i = 0; i < 8; i++)begin
            read(12'h040 + (i*4));    // all PKT_MEM words
        end
    endtask
endclass
