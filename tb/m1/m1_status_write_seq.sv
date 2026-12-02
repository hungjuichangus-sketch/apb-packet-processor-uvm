class m1_status_write_seq extends apb_base_seq;
    `uvm_object_utils(m1_status_write_seq)

    function new(string name = "m1_status_write_seq");
        super.new(name);
    endfunction

    task body();
        read(12'h008);
        write(12'h008, 32'hFFFF_FFFF);
        read(12'h008);
    endtask
endclass
