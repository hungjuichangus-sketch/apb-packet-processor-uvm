// G10: CSR accesses never change the SRAM.
class m1_pkt_mem_isolation_seq extends apb_base_seq;
    `uvm_object_utils(m1_pkt_mem_isolation_seq)

    function new(string name = "m1_pkt_mem_isolation_seq");
        super.new(name);
    endfunction

    task body();
        for(int i = 0; i < 8; i++)begin
            write(12'h040 + (i*4), 32'h1111_1111 * (i+1));
        end
        for(int i = 0; i < 11; i++)begin
            // CTRL gets 0 so that no start is requested
            write(i*4, (i == 0) ? 32'h0 : 32'hFFFF_FFFF);
            read(i*4);
        end
        for(int i = 0; i < 8; i++)begin
            read(12'h040 + (i*4));
        end
    endtask
endclass
