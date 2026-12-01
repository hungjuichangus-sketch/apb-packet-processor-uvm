class m1_unused_bits_seq extends apb_base_seq;
    `uvm_object_utils(m1_unused_bits_seq)

    function new(string name = "m1_unused_bits_seq");
        super.new(name);
    endfunction

    task body();
        write(12'h004, 32'hFFFF_FFFF);
        read(12'h004);
        write(12'h00C, 32'hFFFF_FFFF);
        read(12'h00C);
        write(12'h014, 32'hFFFF_FFFF);
        read(12'h014);
    endtask
endclass
