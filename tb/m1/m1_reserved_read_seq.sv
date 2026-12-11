class m1_reserved_read_seq extends apb_base_seq;
    `uvm_object_utils(m1_reserved_read_seq)

    function new(string name = "m1_reserved_read_seq");
        super.new(name);
    endfunction

    task body();
        for(int i = 0; i < 5; i++)begin
            read(12'h2C + (i*4));
        end
    endtask
endclass
