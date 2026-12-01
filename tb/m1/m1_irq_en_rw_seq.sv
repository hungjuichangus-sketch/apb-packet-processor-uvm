class m1_irq_en_rw_seq extends apb_base_seq;
    `uvm_object_utils(m1_irq_en_rw_seq)

    function new(string name = "m1_irq_en_rw_seq");
        super.new(name);
    endfunction

    task body();
        write(12'h00C, 32'h0000_0001);
        read(12'h00C);
        write(12'h00C, 32'h0000_0002);
        read(12'h00C);
        write(12'h00C, 32'h0000_0003);
        read(12'h00C);
        write(12'h00C, 32'h0000_0000);
        read(12'h00C);
    endtask
endclass
