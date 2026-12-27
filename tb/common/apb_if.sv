`include "uvm_macros.svh"
interface apb_if(input logic PCLK, PRESETn);
    import uvm_pkg::*;
    logic PSEL;
    logic PENABLE;
    logic PWRITE;
    logic [11:0] PADDR;
    logic [31:0] PWDATA;
    logic [31:0] PRDATA;
    logic PREADY;
    logic PSLVERR;

    clocking drv_cb @(posedge PCLK);
        output PSEL, PENABLE, PWRITE, PADDR, PWDATA;
        input PRDATA, PREADY, PSLVERR;
    endclocking

    clocking mon_cb @(posedge PCLK);
        input PSEL, PENABLE, PWRITE, PADDR, PWDATA,
              PRDATA, PREADY, PSLVERR;
    endclocking

    modport DRV (clocking drv_cb,
                input PCLK, PRESETn);
    modport MON (clocking mon_cb,
                input PCLK, PRESETn);

    sequence s_setup;
        PSEL && !PENABLE;
    endsequence

    sequence s_access;
        PSEL && PENABLE;
    endsequence

    property p_penable_needs_psel;
        @(posedge PCLK) disable iff (!PRESETn)
        PENABLE |-> PSEL;
    endproperty
    a_penable_needs_psel: assert property(p_penable_needs_psel)
        else `uvm_error("SVA", "PENABLE high without PSEL")

    property p_setup_then_access;
        @(posedge PCLK) disable iff (!PRESETn)
        s_setup |=> s_access;
    endproperty
    a_setup_then_access: assert property(p_setup_then_access)
        else `uvm_error("SVA", "ACCESS was not next to SETUP")

    property p_stable_in_access;
        @(posedge PCLK) disable iff (!PRESETn)
        s_access |-> $stable(PADDR) && $stable(PWRITE) && $stable(PWDATA);
    endproperty
    a_stable_in_access: assert property(p_stable_in_access)
        else `uvm_error("SVA", "Data was not stable in access")

    property p_penable_drops;
        @(posedge PCLK) disable iff (!PRESETn)
        s_access |=> PENABLE == 0;
    endproperty
    a_penable_drops: assert property(p_penable_drops)
        else `uvm_error("SVA", "PENABLE didn't drop after ACCESS")

    property p_pslverr_only_in_access;
        @(posedge PCLK) disable iff (!PRESETn)
        PSLVERR |-> s_access;
    endproperty
    a_pslverr_only_in_access: assert property(p_pslverr_only_in_access)
        else `uvm_error("SVA", "PSLVERR is high outside access")

    property p_prdata_zero_outside_read;
        @(posedge PCLK) disable iff (!PRESETn)
        (PRDATA != 0) |-> (PSEL && !PWRITE);
    endproperty

    a_prdata_zero_outside_read: assert property(p_prdata_zero_outside_read)
        else `uvm_error("SVA", "PRDATA is not zero outside a read transfer")

endinterface

