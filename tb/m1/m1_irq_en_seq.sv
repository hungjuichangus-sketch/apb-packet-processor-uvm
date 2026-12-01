class m1_irq_en_seq extends apb_base_seq;
    `uvm_object_utils(m1_irq_en_seq)

    function new(string name = "m1_irq_en_seq");
        super.new(name);
    endfunction

    task body();
        read(12'h00C);
    endtask
endclass
