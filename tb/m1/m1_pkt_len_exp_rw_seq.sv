class m1_pkt_len_exp_rw_seq extends apb_base_seq;
    `uvm_object_utils(m1_pkt_len_exp_rw_seq)

    function new(string name = "m1_pkt_len_exp_rw_seq");
        super.new(name);
    endfunction

    task body();
        for(int i = 0; i < 64; i++)begin
            write(12'h014, i);
            read(12'h014);
        end
    endtask
endclass
