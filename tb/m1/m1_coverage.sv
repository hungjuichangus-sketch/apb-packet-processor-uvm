class m1_coverage extends uvm_subscriber #(apb_item);
    `uvm_component_utils(m1_coverage)

    apb_item item;

    covergroup cg_apb_access;
        option.per_instance = 1;
        cp_region: coverpoint item.PADDR{
            bins csr = {[12'h000:12'h02B]};
            bins reserved = {[12'h02C:12'h03F]};
            bins pkt_mem = {[12'h040:12'h05F]};
            bins undefined = {[12'h060:12'hFFF]};
        }
        cp_rw: coverpoint item.PWRITE{
            bins write = {1};
            bins read = {0};
        }
        cp_align: coverpoint (item.PADDR[1:0] != 0){
            bins aligned = {0};
            bins misaligned = {1};
        }
        cp_csr_reg: coverpoint item.PADDR{
            bins ctrl = {12'h000};
            bins cfg = {12'h004};
            bins status = {12'h008};
            bins irq_en = {12'h00C};
            bins irq_sta = {12'h010};
            bins pkt_len_exp = {12'h014};
            bins res_pkt_len = {12'h018};
            bins res_pkt_type = {12'h01C};
            bins res_payload_sum = {12'h020};
            bins res_payload_xor = {12'h024};
            bins err_flag = {12'h028};
        }
        cp_pkt_word: coverpoint item.PADDR[4:2]
            iff (item.PADDR inside {[12'h040:12'h05C]} && item.PADDR[1:0] == 0){
                bins word[] = {[0:7]};
        }
        cp_slverr: coverpoint item.PSLVERR{
            bins ok = {0};
            bins err = {1};
        }
        cx_region_rw: cross cp_region, cp_rw;
        cx_csr_rw: cross cp_csr_reg, cp_rw;
        cx_region_slverr: cross cp_region, cp_slverr{
            ignore_bins reserved_ok = binsof(cp_region.reserved) && binsof(cp_slverr.ok);
            ignore_bins undefined_ok = binsof(cp_region.undefined) && binsof(cp_slverr.ok);
        }
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_apb_access = new();
    endfunction

    function void write(apb_item t);
        item = t;
        cg_apb_access.sample();
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("COV", $sformatf("cg_apb_access = %0.2f%%", cg_apb_access.get_inst_coverage()), UVM_LOW)
    endfunction
endclass
