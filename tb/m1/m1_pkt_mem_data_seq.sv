// G4: all 32 data bits are stored.
class m1_pkt_mem_data_seq extends apb_base_seq;
    `uvm_object_utils(m1_pkt_mem_data_seq)

    function new(string name = "m1_pkt_mem_data_seq");
        super.new(name);
    endfunction

    task write_read(bit [31:0] data);
        write(12'h040, data);
        read(12'h040);
    endtask

    task body();
        write_read(32'hFFFF_FFFF);
        write_read(32'h0000_0000);
        write_read(32'hA5A5_A5A5);
        write_read(32'h5A5A_5A5A);
        for(int i = 0; i < 32; i++)begin
            write_read(32'h1 << i);    // walking one
        end
    endtask
endclass
