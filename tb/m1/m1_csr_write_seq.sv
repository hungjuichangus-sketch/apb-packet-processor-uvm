class m1_csr_write_seq extends apb_base_seq;
    `uvm_object_utils(m1_csr_write_seq)

    function new(string name = "m1_csr_write_seq");
        super.new(name);
    endfunction

    task body();
        write(12'h000, 32'h0000_0000);
        write(12'h004, 32'hFFFF_FFFF);
        write(12'h00C, 32'hFFFF_FFFF);
        write(12'h010, 32'hFFFF_FFFF);
        write(12'h014, 32'hFFFF_FFFF);
    endtask
endclass
