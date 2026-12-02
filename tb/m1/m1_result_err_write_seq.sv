class m1_result_err_write_seq extends apb_base_seq;
    `uvm_object_utils(m1_result_err_write_seq)

    function new(string name = "m1_result_err_write_seq");
        super.new(name);
    endfunction

    task body();
        read(12'h018);
        read(12'h01C);
        read(12'h020);
        read(12'h024);
        read(12'h028);
        write(12'h018, 32'hFFFF_FFFF);
        write(12'h01C, 32'hFFFF_FFFF);
        write(12'h020, 32'hFFFF_FFFF);
        write(12'h024, 32'hFFFF_FFFF);
        write(12'h028, 32'hFFFF_FFFF);
        read(12'h018);
        read(12'h01C);
        read(12'h020);
        read(12'h024);
        read(12'h028);
    endtask
endclass
