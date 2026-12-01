class m1_result_err_seq extends apb_base_seq;
    `uvm_object_utils(m1_result_err_seq)

    function new(string name = "m1_result_err_seq");
        super.new(name);
    endfunction

    task body();
        read(12'h018);
        read(12'h01C);
        read(12'h020);
        read(12'h024);
        read(12'h028);
    endtask
endclass
