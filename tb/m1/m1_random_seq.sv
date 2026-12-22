class m1_random_seq extends apb_base_seq;
    `uvm_object_utils(m1_random_seq)
    function new(string name = "m1_random_seq");
        super.new(name);
    endfunction

    task body();
        repeat(1000)begin
            item = apb_item::type_id::create("item");
            start_item(item);
            if(!item.randomize() with {
                    item.PADDR dist{
                        [12'h000:12'h02B] :/ 50,    //CSR
                        [12'h02C:12'h03F] :/ 10,    //reserved
                        [12'h040:12'h05F] :/ 30,    //PKT_MEM
                        [12'h060:12'hFFF] :/ 10     //undefined
                    };
                    item.misaligned dist{
                        0 := 94,
                        1 := 6
                    };
                    })
                `uvm_fatal("SEQ", "Randomization failed")
            finish_item(item);
        end
    endtask
endclass
