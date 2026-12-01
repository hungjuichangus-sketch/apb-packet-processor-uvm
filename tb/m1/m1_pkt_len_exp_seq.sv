class m1_pkt_len_exp_seq extends apb_base_seq;
    `uvm_object_utils(m1_pkt_len_exp_seq)

    function new(string name = "m1_pkt_len_exp_seq");
        super.new(name);
    endfunction

    task body();
        read(12'h014);
    endtask
endclass
