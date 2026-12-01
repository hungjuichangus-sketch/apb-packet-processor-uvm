# Test plan draft for M1 `apb_slave_if` (AI-drafted)

This file is a **draft written by the AI assistant** for the rows that are still empty in `doc/test-plan-m1.md`
(A4-A8, B3-B8, D, E, F, G, H, I). The rows you wrote yourself (A1-A3, B1-B2, C1-C9) stay in your file and are not repeated here.
The IDs match the empty slots in your plan, so a row you accept can be copied over under the same ID.

Source: spec v1.02 sections 4, 5, 6, 8 and the decisions D1-D16 in `doc/design-decisions.md`. Written from the spec only, not from the RTL.

## How to use this draft

This draft is a starting point, not a finished plan. Before a row goes into your plan you should do three things:

1. **Check the row against the cited spec section.** If the spec does not say it, delete the row or mark it as an assumption.
2. **Find at least two things this draft missed** (a register, a corner case, a decision). A plan you only copied is not a plan you understand.
3. **Fill the `Test` column yourself** with the sequence/test name you write, then update `Status`.

In the resume or README, do not describe the test plan as written by you alone. Say that it was drafted with AI assistance and reviewed against the spec.

## The `Env` column

It tells you what the testbench needs before the row can be run.

| Env | Meaning | Available now? |
|---|---|---|
| APB | Only `write()` / `read()` over the APB agent; the scoreboard checks the result | Yes |
| pin | Needs an M3-side monitor to sample M1 output pins (`algo_mode_o`, `start_o`, `irq_o`, `pkt_mem_*` ...) | No: `m3side_*` is empty |
| M3in | Needs the M3-side driver to drive M1 inputs (`busy_i`, `done_i`, `format_ok_i`, error flags, `res_*_i`) | No: `m3side_*` is empty |
| chk | A cycle-level checker or assertion on the APB interface, not a transaction check | No |
| rand | Constrained-random or functional coverage | Only on EDA Playground (local Questa Starter blocks it) |

A row with `APB + pin` can be run in two steps: the APB part now, the pin part later (mark it `PARTIAL` in between, like B1 and B2).

## Suggested order

1. APB-only rows: A4, A6, A7, B3-B7 (APB part), D1, D2, F1-F6, G1-G5, G9, H2, H3, H4, H6 (APB part).
2. Build the `m3side` monitor and driver.
3. Then the pin rows and the M3in rows: A5, A8, B3-B5 pins, B8, D3-D6, E1-E13, G6-G8, G10.
4. Last: H1, F7, F8 (checker), I1, I2 (random and coverage).

## A. Reset values (spec 5.2)

| ID | Feature | Spec | How checked | Env | Test | Status |
|---|---|---|---|---|---|---|
| A4 | After reset, IRQ_EN reads 0 | 5.2 | Reset, read 0x00C, expect 32'h0 | APB | | TODO |
| A5 | After reset, IRQ_STA reads 0 and irq_o is 0 | 5.2, 8.2 | Reset, read 0x010, expect 32'h0; irq_o low | APB + pin | | TODO |
| A6 | After reset, PKT_LEN_EXP reads 0 | 5.2 | Reset, read 0x014, expect 32'h0 | APB | | TODO |
| A7 | After reset, the result and error registers read 0 | 5.2 | All M3 inputs at 0. Read 0x018, 0x01C, 0x020, 0x024, 0x028, expect 32'h0 each | APB | | TODO |
| A8 | After reset, the M1 output pins have their reset values | 5.2 | enable_o=0, start_o=0, algo_mode_o=1, type_mask_o=4'b1111, exp_pkt_len_o=0, done_irq_en_o=0, err_irq_en_o=0, irq_o=0, pkt_mem_we_o=0, pkt_mem_re_o=0 | pin | | TODO |

## B. RW registers (spec 5.1, 5.2, D16)

| ID | Feature | Spec | How checked | Env | Test | Status |
|---|---|---|---|---|---|---|
| B3 | CTRL.enable is stored, readable, and appears on enable_o | 5.2 | Write CTRL=32'h1 (enable=1, start=0): read 0x000, expect 32'h1, enable_o=1. Write CTRL=32'h0: read, expect 32'h0, enable_o=0 | APB + pin | | TODO |
| B4 | IRQ_EN[1:0] are stored, readable, and appear on done_irq_en_o / err_irq_en_o | 5.2, D12 | Write 32'h1, 32'h2, 32'h3, 32'h0 in turn: after each, read 0x00C, expect the same value, and check the two pins. The pins are unconnected at ppa_top, but M1 still has them | APB + pin | | TODO |
| B5 | PKT_LEN_EXP[5:0] is stored, readable, and appears on exp_pkt_len_o | 5.2 | Write 6'h00, 6'h01, 6'h20, 6'h2A, 6'h15, 6'h3F: read 0x014, expect the same, exp_pkt_len_o equal | APB + pin | | TODO |
| B6 | Bits outside the defined fields are not stored | 5.2 | Write 32'hFFFF_FFFF to CFG: read, expect 32'h0000_00F1. To IRQ_EN: expect 32'h3. To PKT_LEN_EXP: expect 32'h3F. (The spec gives the field widths only. Confirm that "reads 0" is what you accept.) | APB | | TODO |
| B7 | RW registers do not disturb each other | 5.2 | Write a different non-default value to CFG, IRQ_EN and PKT_LEN_EXP, then read all three back. Then rewrite one and check the other two kept their values | APB | | TODO |
| B8 | CFG, IRQ_EN and PKT_LEN_EXP can be written while busy_i=1 | D16 | Drive busy_i=1, write all three, expect PSLVERR=0, read back the new values | APB + M3in | | TODO |

## D. RO registers and status pass-through (spec 5.1, 5.2, 8.1, 8.3, D4)

| ID | Feature | Spec | How checked | Env | Test | Status |
|---|---|---|---|---|---|---|
| D1 | Writing STATUS gives PSLVERR=1 and the value does not change | 5.1, 8.3, D4 | Write 32'hFFFF_FFFF to 0x008, expect PSLVERR=1. Read back, expect the same value as before | APB | | TODO |
| D2 | Writing any RES_* or ERR_FLAG gives PSLVERR=1 and the value does not change | 5.1, 8.3, D4 | For 0x018, 0x01C, 0x020, 0x024, 0x028: write 32'hFFFF_FFFF, expect PSLVERR=1, read back the unchanged value | APB | | TODO |
| D3 | STATUS bits show the M3 inputs | 5.2, 8.1 | Drive busy_i, done_i, format_ok_i, and the error flags one at a time and in combinations. Read 0x008. Expect bit0=busy_i, bit1=done_i, bit2=OR of the three error inputs, bit3=format_ok_i | M3in | | TODO |
| D4 | RES_* registers show the M3 result inputs | 5.2 | Drive res_pkt_len_i (6 bit), res_pkt_type_i, res_payload_sum_i, res_payload_xor_i with distinct values (including all ones and all zeros). Read 0x018-0x024, expect the value in the low bits and 0 above | M3in | | TODO |
| D5 | ERR_FLAG bits show the three error inputs | 5.2, 9.1 | Drive length_error_i, type_error_i, chk_error_i through all 8 combinations. Read 0x028, expect bit0=length_error, bit1=type_error, bit2=chk_error, upper bits 0 | M3in | | TODO |
| D6 | STATUS and RES_* follow their inputs; nothing is latched | 8.1 | Set an input, read it, clear it, read again: the second read shows the cleared value. Do this for done_i and for one RES_* register | M3in | | TODO |

## E. Interrupts and RW1C IRQ_STA (spec 5.1, 8.2, D4, D6, D15)

| ID | Feature | Spec | How checked | Env | Test | Status |
|---|---|---|---|---|---|---|
| E1 | done_i rising with done_irq_en=1 sets done_irq in the same beat | 8.2, D6 | Set IRQ_EN[0]=1. Raise done_i. In the cycle where done_i first reads 1, IRQ_STA[0]=1 and irq_o=1 | M3in + pin | | TODO |
| E2 | done_i rising with done_irq_en=0 sets nothing | 8.2 | IRQ_EN[0]=0, raise done_i: IRQ_STA[0] stays 0, irq_o stays 0. Then set IRQ_EN[0]=1 while done_i is still high: IRQ_STA[0] stays 0 (needs a rising edge) | M3in + pin | | TODO |
| E3 | Only the rising edge of done_i sets the flag | 8.2 | IRQ_EN[0]=1, raise done_i, clear IRQ_STA[0] by writing 1 while done_i is still high: the flag stays 0. Drop done_i and raise it again: the flag sets again | M3in + pin | | TODO |
| E4 | err_irq is set when done_i rises with an error active and err_irq_en=1 | 8.2 | IRQ_EN[1]=1, drive one error input, raise done_i: IRQ_STA[1]=1, irq_o=1. Repeat for each of the three error inputs | M3in + pin | | TODO |
| E5 | err_irq is not set when err_irq_en=0 | 8.2 | IRQ_EN[1]=0, error active, raise done_i: IRQ_STA[1] stays 0 | M3in | | TODO |
| E6 | err_irq is not set when done_i rises with no error | 8.2 | IRQ_EN[1]=1, all error inputs 0, raise done_i: IRQ_STA[1] stays 0 | M3in | | TODO |
| E7 | irq_o is the OR of done_irq and err_irq, with no extra delay | 8.2 | Make done_irq alone, err_irq alone, and both set: irq_o is 1 in each case, in the same cycle the flag shows | M3in + pin | | TODO |
| E8 | Writing 1 to IRQ_STA[0] clears done_irq and irq_o drops | 5.1, 8.2 | Set done_irq, write 32'h1 to 0x010: read shows IRQ_STA[0]=0, irq_o=0 (if err_irq is 0) | M3in + pin | | TODO |
| E9 | The two IRQ_STA bits clear independently | 5.1 | Set both flags. Write 32'h1: only bit0 clears. Write 32'h2: only bit1 clears | M3in | | TODO |
| E10 | Writing 0 to an IRQ_STA bit changes nothing | 5.1 | Set both flags, write 32'h0 to 0x010: both stay 1 | M3in | | TODO |
| E11 | Writing 1 to a flag that is 0 does not set it | 5.1 | With both flags 0, write 32'h3 to 0x010: both stay 0 | APB | | TODO |
| E12 | A set event and a clear in the same beat: the event wins | D15 | With done_irq already 1, write 1 to clear it in the same cycle where done_i rises again: the flag ends up 1. The timing is tight; align it with the M3-side driver | M3in + pin | | TODO |
| E13 | Writing IRQ_STA gives PSLVERR=0 | D4 | Write 0x010 with 32'h0, 32'h1, 32'h3: PSLVERR=0 each time | APB | | TODO |

## F. Address map and PSLVERR (spec 4.2, 8.3, D2, D3, D4, D13)

| ID | Feature | Spec | How checked | Env | Test | Status |
|---|---|---|---|---|---|---|
| F1 | Reading every defined CSR gives PSLVERR=0 | 4.2, 8.3 | Read 0x000, 0x004, 0x008, 0x00C, 0x010, 0x014, 0x018, 0x01C, 0x020, 0x024, 0x028: PSLVERR=0 each | APB | | TODO |
| F2 | Writing every writable CSR gives PSLVERR=0 | 8.3, D4 | Write CTRL (use 32'h0, so no start), CFG, IRQ_EN, IRQ_STA, PKT_LEN_EXP: PSLVERR=0 each | APB | | TODO |
| F3 | Reading the reserved range 0x02C-0x03F gives PSLVERR=1 and PRDATA=0 | 4.2, D13 | Read 0x02C, 0x030, 0x034, 0x038, 0x03C: PSLVERR=1, PRDATA=0 | APB | | TODO |
| F4 | Writing the reserved range 0x02C-0x03F gives PSLVERR=1 and no side effect | 4.2, 8.3 | Write 32'hFFFF_FFFF to each aligned address in the range, expect PSLVERR=1. Then read every CSR: all unchanged | APB | | TODO |
| F5 | Undefined addresses (0x060 and above) give PSLVERR=1, PRDATA=0 on read, and no side effect on write | 4.2, 8.3, D13 | Read and write 0x060, 0x064, 0x100, 0x7FC, 0xFFC. Expect PSLVERR=1, read data 0. After the writes, read every CSR and a PKT_MEM word: all unchanged | APB | | TODO |
| F6 | Misaligned addresses give PSLVERR=1 and no side effect | 4.2, D3 | Read and write 0x001, 0x002, 0x003 (inside CTRL), 0x005, 0x041, 0x05D, 0x05E, 0x05F: PSLVERR=1, read data 0, nothing changes (check CTRL, CFG, and PKT_MEM word 0 afterwards) | APB | | TODO |
| F7 | PSLVERR is 0 in SETUP and when idle, even for a transfer that will fail | D13 | For a transfer to a reserved address, sample PSLVERR in the SETUP cycle and in idle cycles: 0. It rises only in the ACCESS cycle | chk | | TODO |
| F8 | PRDATA is 0 outside a read ACCESS, and during write transfers | D2 | Sample PRDATA in SETUP, idle, and in the ACCESS of a write: 0 | chk | | TODO |

## G. PKT_MEM window (spec 6, D2)

| ID | Feature | Spec | How checked | Env | Test | Status |
|---|---|---|---|---|---|---|
| G1 | The eight words map to 0x040 + 4N | 6.1 | Write a different value to each of 0x040-0x05C, read each back, expect its own value. On the M1 to M2 pins, check pkt_mem_addr_o=N and pkt_mem_wdata_o=the data when pkt_mem_we_o=1 | APB + pin | | TODO |
| G2 | Write order does not matter | 6.1 | Write the eight words in reverse order, read back in order: each value is correct (no address aliasing) | APB | | TODO |
| G3 | Writing one word does not disturb the others | 6.1 | Fill all eight with known values, rewrite word 3 only, read all: only word 3 changed | APB | | TODO |
| G4 | The full 32 bits are stored | 6.2 | For one word, write and read back 32'h0000_0000, 32'hFFFF_FFFF, 32'hA5A5_A5A5, 32'h5A5A_5A5A, and a walking-one pattern | APB | | TODO |
| G5 | Reading PKT_MEM gives the SRAM content with PSLVERR=0 | 6.3, D2 | Read each word after writing it: expect the data in the ACCESS cycle, PSLVERR=0. On the pins, pkt_mem_re_o rises in SETUP | APB + pin | | TODO |
| G6 | Writing PKT_MEM while busy_i=1 gives PSLVERR=1 and the SRAM is unchanged | 6.3, 8.3 | Write word 0 with a known value, drive busy_i=1, write a different value to word 0: PSLVERR=1. Read back: the old value. pkt_mem_we_o never pulses | M3in + pin | | TODO |
| G7 | Reading PKT_MEM while busy_i=1 is allowed | 6.3 | Drive busy_i=1, read a word: PSLVERR=0 and the stored value | M3in | | TODO |
| G8 | Writes work again after busy_i drops | 6.3 | busy_i=1 then 0: write a new value to word 0, PSLVERR=0, read back the new value | M3in | | TODO |
| G9 | Back-to-back PKT_MEM reads return the right data | D2 | Fill eight words, then read all eight with no idle cycles between transfers: every read returns its own word (tests the 1-cycle SRAM latency) | APB | | TODO |
| G10 | CSR accesses never touch the SRAM | 6.3 | Run reads and writes to every CSR: pkt_mem_we_o stays 0, and PKT_MEM content is unchanged afterwards | APB + pin | | TODO |

## H. APB protocol behaviour (spec 4.1)

| ID | Feature | Spec | How checked | Env | Test | Status |
|---|---|---|---|---|---|---|
| H1 | PREADY is 1 in every ACCESS cycle, so a transfer takes two cycles | 4.1 | An assertion or checker: whenever PSEL && PENABLE, PREADY==1. Count cycles per transfer: 2 | chk | | TODO |
| H2 | A write takes effect at the end of ACCESS | 4.1 | Write a register, then read it in the very next transfer: the new value | APB | | TODO |
| H3 | Back-to-back transfers with no idle cycle work | 4.1 | A long mixed sequence of reads and writes with PSEL held high between transfers: all results correct | APB | | TODO |
| H4 | Idle gaps between transfers change nothing | 4.1 | Same sequence as H3 with gaps of 1, 2, 5 idle cycles: same results | APB | | TODO |
| H5 | A reset in the middle of operation returns every register to its reset value | 5.2 | Write non-default values to CFG, IRQ_EN, PKT_LEN_EXP, CTRL. Assert PRESETn low, release, read all: reset values (A1-A7). Also assert reset between SETUP and ACCESS of a write: the write has no effect | APB | | TODO |
| H6 | Reads have no side effects | 5.1 | Read IRQ_STA twice with a flag set: both reads show the flag. Read STATUS, RES_*, ERR_FLAG repeatedly: nothing changes (RW1C needs a write) | M3in | | TODO |

## I. Rows that fit nowhere above

| ID | Feature | Spec | How checked | Env | Test | Status |
|---|---|---|---|---|---|---|
| I1 | Random legal traffic is checked against the model | all | Constrained-random reads and writes to CSRs and PKT_MEM (long run, random gaps); the scoreboard compares every transfer. Run it on EDA Playground | rand | | TODO |
| I2 | Every address class and every register has been exercised | all | Functional coverage: each CSR read and written, each PKT_MEM word read and written, reserved, undefined, misaligned, busy=0 and busy=1 for PKT_MEM writes | rand | | TODO |

## Things this draft does not cover (your turn)

Use this list when you do your review. The draft above leaves these for you to decide:

- The register CTRL itself: only B3 covers `enable`; `start` is your section C. Check whether C is complete, for example a write of CTRL=32'h3 when `enable=1` already: does `enable` stay 1?
- Open decisions D7-D11 are M3 behaviour. They are not part of M1 and have no rows here.
- Whether "unused bits read 0" (B6) is really what you want to require.
- Any row you think is redundant. Delete it.
