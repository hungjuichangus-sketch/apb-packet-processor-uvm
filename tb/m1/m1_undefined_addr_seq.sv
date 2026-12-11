// F5: addresses 0x060 and above give PSLVERR=1, PRDATA=0, no side effect.
class m1_undefined_addr_seq extends m1_addr_err_base_seq;
    `uvm_object_utils(m1_undefined_addr_seq)

    function new(string name = "m1_undefined_addr_seq");
        super.new(name);
    endfunction

    task body();
        // first and last undefined words, plus addresses whose low bits
        // match a real register or PKT_MEM word (catches partial decoding)
        bit [11:0] addr_list[] = '{12'h060, 12'h064, 12'h100, 12'h104, 12'h140, 12'h7FC, 12'hFFC};

        write_baseline();
        foreach(addr_list[i])begin
            write(addr_list[i], 32'hFFFF_FFFF);
            read(addr_list[i]);
        end
        read_back_all();
    endtask
endclass
