class m1_csr_read_seq extends apb_base_seq;
    `uvm_object_utils(m1_csr_read_seq)

    function new(string name = "m1_csr_read_seq");
        super.new(name);
    endfunction

    task body();
        for(int i = 0; i < 11; i++)begin
            read(i*4);
        end
    endtask
endclass
