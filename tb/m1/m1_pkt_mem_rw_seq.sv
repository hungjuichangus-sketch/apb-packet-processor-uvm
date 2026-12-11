// G1, G2, G3, G5: word mapping, write order, no disturbance between words.
class m1_pkt_mem_rw_seq extends apb_base_seq;
    `uvm_object_utils(m1_pkt_mem_rw_seq)

    function new(string name = "m1_pkt_mem_rw_seq");
        super.new(name);
    endfunction

    task read_all_words();
        for(int i = 0; i < 8; i++)begin
            read(12'h040 + (i*4));
        end
    endtask

    task body();
        // G1: a different value in every word
        for(int i = 0; i < 8; i++)begin
            write(12'h040 + (i*4), 32'hA000_0000 + i);
        end
        read_all_words();

        // G2: reverse order
        for(int i = 7; i >= 0; i--)begin
            write(12'h040 + (i*4), 32'hB000_0000 + i);
        end
        read_all_words();

        // G3: rewrite word 3 only
        write(12'h04C, 32'hDEAD_BEEF);
        read_all_words();
    endtask
endclass
