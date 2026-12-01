`include "uvm_macros.svh"

package m1_pkg;
    import uvm_pkg::*;
    import apb_pkg::*;

    `include "m1_ref_model.sv"
    `include "m1_scoreboard.sv"
    `include "m1_env.sv"
    `include "m1_reset_seq.sv"
    `include "m1_base_test.sv"
    `include "m1_reset_test.sv"
    `include "m1_cfg_algo_mode_seq.sv"
    `include "m1_cfg_algo_mode_test.sv"
    `include "m1_cfg_type_mask_seq.sv"
    `include "m1_cfg_type_mask_test.sv"
    `include "m1_status_seq.sv"
    `include "m1_status_test.sv"
    `include "m1_irq_en_seq.sv"
    `include "m1_irq_en_test.sv"
    `include "m1_irq_sta_seq.sv"
    `include "m1_irq_sta_test.sv"
    `include "m1_pkt_len_exp_seq.sv"
    `include "m1_pkt_len_exp_test.sv"
    `include "m1_result_err_seq.sv"
    `include "m1_result_err_test.sv"
    `include "m1_ctrl_enable_seq.sv"
    `include "m1_ctrl_enable_test.sv"
    `include "m1_irq_en_rw_seq.sv"
    `include "m1_irq_en_rw_test.sv"
endpackage
