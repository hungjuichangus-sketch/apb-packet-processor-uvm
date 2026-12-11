class m1_reserved_write_seq extends apb_base_seq;
    `uvm_object_utils(m1_reserved_write_seq)

    function new(string name = "m1_reserved_write_seq");
        super.new(name);
    endfunction

    task body();
        write(12'h004, 32'h0000_0000);
        for(int i = 0; i < 5; i++)begin
            write(12'h2C + (4*i), 32'hFFFF_FFFF);
        end
        for(int i = 0; i < 11; i++)begin
            read(12'h0 + (i*4));
        end
    endtask
endclass
