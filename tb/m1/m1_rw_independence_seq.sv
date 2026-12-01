class m1_rw_independence_seq extends apb_base_seq;
    `uvm_object_utils(m1_rw_independence_seq)

    function new(string name = "m1_rw_independence_seq");
        super.new(name);
    endfunction

    task body();
        write(12'h004, 32'h0000_00C0);
        write(12'h00C, 32'h0000_0001);
        write(12'h014, 32'h0000_0013);
        read(12'h004);
        read(12'h00C);
        read(12'h014);

        write(12'h004, 32'h0000_00D0);
        read(12'h004);
        read(12'h00C);
        read(12'h014);
    endtask
endclass
