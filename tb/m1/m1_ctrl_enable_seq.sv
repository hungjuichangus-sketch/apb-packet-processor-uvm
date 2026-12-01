class m1_ctrl_enable_seq extends apb_base_seq;
    `uvm_object_utils(m1_ctrl_enable_seq)

    function new(string name = "m1_ctrl_enable_seq");
        super.new(name);
    endfunction

    task body();
        write(12'h000, 32'h0000_0001);
        read(12'h000);
        write(12'h000, 32'h0000_0000);
        read(12'h000);
    endtask
endclass
