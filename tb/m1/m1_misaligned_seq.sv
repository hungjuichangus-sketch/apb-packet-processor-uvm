// F6: PADDR[1:0] != 0 gives PSLVERR=1 and no side effect (decision D3).
class m1_misaligned_seq extends m1_addr_err_base_seq;
    `uvm_object_utils(m1_misaligned_seq)

    function new(string name = "m1_misaligned_seq");
        super.new(name);
    endfunction

    task body();
        bit [11:0] addr_list[] = '{12'h001, 12'h002, 12'h003, 12'h005, 12'h00D, 12'h015,
                                   12'h041, 12'h042, 12'h05D, 12'h05E, 12'h05F};

        write_baseline();
        foreach(addr_list[i])begin
            write(addr_list[i], 32'hFFFF_FFFF);
            read(addr_list[i]);
        end
        read_back_all();
    endtask
endclass
