# Test plan: M1 `apb_slave_if`

Source: spec v1.02 sections 4, 5, 6, 8 and the decisions D2-D6, D13-D16 in `doc/design-decisions.md`.
Write this plan from the **spec only**. Do not read `rtl/apb_slave_if.sv` while writing tests.

## How to fill this plan

Every row is one thing the spec says the design must do. Your job is to prove it with a test.

| Column | Meaning |
|---|---|
| ID | A short name you can quote in the test and in failure messages |
| Feature | What the design must do, in plain words |
| Spec | Where the spec says it. `Dn` is a decision from the plan |
| How checked | What the test drives and what it compares |
| Test | The name of the testbench task that covers this row |
| Status | `TODO`, `WRITTEN`, `PASS`, `FAIL`, `PARTIAL` (part of the row passes, the rest is pending: B1, B2 pass over APB, the pin check on algo_mode_o / type_mask_o waits for the M3-side monitor) |

Rule: a row is `PASS` only when a self-checking test that compares against an expected value from the spec passes. Running a line without checking its result does not count.

The rows below are empty on purpose. Add or delete rows freely; the IDs are only labels.

## Markdown table template

Rules: each row is one line; cells are separated by `|`; the second line (dashes) is required; no blank line inside the table.

```
| ID | Feature | Spec | How checked | Test | Status |
|---|---|---|---|---|---|
| X1 | One sentence on what must happen | 5.2 | Drive ..., expect ... | t_name | TODO |
```

Tips: write `\|` if you need a `|` inside a cell; keep cells short; put long notes below the table.

## Testbench environment note

For M1 tests the bench contains M1 and M2 connected as in `doc/port-connections.md`.
M3 does not exist yet, so **your testbench drives the M3 side directly**: `busy_i`, `done_i`, `format_ok_i`, `length_error_i`, `type_error_i`, `chk_error_i`, `res_*_i`.
That lets you create any M3 situation (error, done, busy) on demand.

## A. Reset values (spec 5.2)

| ID | Feature | Spec | How checked | Test | Status |
|---|---|---|---|---|---|
| A1 |After reset, CTRL reads 0 |5.2 |Reset, read 0x000, expect 32'h0| m1_reset_test | PASS |
| A2 |After reset, CFG reads 32'h0000_00F1 |5.2 |Reset, read 0x004 expect 32'h0000_00F1 | m1_reset_test | PASS |
| A3 |After reset, STATUS reads 0 |5.2 |Reset, read 0x008 expect 32'h0 | m1_status_test | PASS |
| A4 |After reset, IRQ_EN reads 0 |5.2 |Reset, read 0x00C, expect 32'h0 | m1_irq_en_test | PASS |
| A5 |After reset, IRQ_STA reads 0 and irq_o is 0 |5.2, 8.2 |Reset, read 0x010, expect 32'h0; irq_o low (the irq_o check waits for the M3-side monitor) | m1_irq_sta_test | PARTIAL |
| A6 |After reset, PKT_LEN_EXP reads 0 |5.2 |Reset, read 0x014, expect 32'h0 | m1_pkt_len_exp_test | PASS |
| A7 |After reset, the result and error registers read 0 |5.2 |All M3 inputs at 0. Read 0x018, 0x01C, 0x020, 0x024, 0x028, expect 32'h0 each | m1_result_err_test | PASS |

## B. RW registers (spec 5.1, 5.2)

| ID | Feature | Spec | How checked | Test | Status |
|---|---|---|---|---|---|
| B1 |CFG[0],algo_mode bit is stored, readable, and appears on algo_mode_o |5.2 |Write CFG=32'h0000_00F0 (algo_mode=0, type_mask=1111): read 0x004, expect 32'h0000_00F0, and algo_mode_o=0 (sampled after the write has finished). Then write CFG=32'h0000_00F1: read, expect 32'h0000_00F1, and algo_mode_o=1 | m1_cfg_algo_mode_test | PARTIAL |
| B2 |CFG[7:4], type_mask is stored and appears on type_mask_o |5.2 |For each ?=0-F (16 values): write CFG=32'h0000_00?0 (algo_mode=0 in every write), read 0x004, expect the same value, and type_mask_o equals ? (sampled after the write has finished) | m1_cfg_type_mask_test | PARTIAL |
| B3 |CTRL.enable is stored, readable, and appears on enable_o |5.2 |Write CTRL=32'h1 (enable=1, start=0): read 0x000, expect 32'h1, enable_o=1 (pin check pending). Write CTRL=32'h0: read, expect 32'h0, enable_o=0 | m1_ctrl_enable_test | PARTIAL |
| B4 |IRQ_EN[1:0] are stored, readable, and appear on done_irq_en_o / err_irq_en_o |5.2, D12 |Write 32'h1, 32'h2, 32'h3, 32'h0 in turn: after each, read 0x00C, expect the same value, and check the two pins (pin check pending) | m1_irq_en_rw_test | PARTIAL |
| B5 |PKT_LEN_EXP[5:0] is stored, readable, and appears on exp_pkt_len_o |5.2 |For each value 0-63: write 0x014, read it back, expect the same value, and exp_pkt_len_o equal (pin check pending) | m1_pkt_len_exp_rw_test | PARTIAL |
| B6 |Bits outside the defined fields are not stored |5.2 |Write 32'hFFFF_FFFF to CFG: read, expect 32'h0000_00F1. To IRQ_EN: expect 32'h3. To PKT_LEN_EXP: expect 32'h3F | m1_unused_bits_test | PASS |
| B7 |RW registers do not disturb each other |5.2 |Write a different non-default value to CFG, IRQ_EN and PKT_LEN_EXP, read all three back. Rewrite CFG, read all three again: IRQ_EN and PKT_LEN_EXP keep their values | m1_rw_independence_test | PASS |

## C. W1P: CTRL.start (spec 5.1, 5.2, D5, D14, D15)

| ID | Feature | Spec | How checked | Test | Status |
|---|---|---|---|---|---|
| C1 |start reads 0 and stores nothing(W1P) |5.1 |Write 1 to 0x000's bit 1(CTRL[1]), and reads it bit 1 should be 0 | | TODO |
| C2 |Accepted start(enable=1 && busy_i=0) gives start_o a pulse |5.2 |After Enable, write CTRL=0x3, a pulse on start_o | | TODO |
| C3 |The pulse last exactly one cycle |5.1 |Sample start_o every cycle after the write, count the high cycle:1 | | TODO |
| C4 |With enable=0, start is rejected |5.2 |With enable=0, write CTRL=0x2 (enable=0, start=1): no start_o pulse | | TODO |
| C5 |With busy_i=1, a start is rejected |5.2 |With enable=1, drive busy_i=1, write CTRL=0x3, no pulse for start_o | | TODO |
| C6 |A rejected start gives PSLVERR=0 |D5 |In C4, C5 check PSLVERR is 0 | | TODO |
| C7 |With enable=1 and busy_i=0, writing CTRL with start=0 never pulses start_o |5.1 |First write CTRL=0x3 and see one pulse (proves a start would be accepted). Then write CTRL=0x1 (enable=1, start=0): no pulse. Then write CTRL=0x0 (enable=0, start=0): no pulse | | TODO |
| C8 |Two accepted starts give two separate pulses |5.2 |enable=1 and busy_i=0 throughout. Write CTRL=0x3, wait a few idle cycles, write CTRL=0x3 again. Count 2 pulses, each 1 cycle long | | TODO |
| C9 |Enable and start written in one write, from enable=0:not started |D14 |Reset, write 0x3 once, no pulse; write 0x3 again, pulse | | TODO |

## D. RO registers and status pass-through (spec 5.1, 5.2, 8.3)

| ID | Feature | Spec | How checked | Test | Status |
|---|---|---|---|---|---|
| D1 |Writing STATUS gives PSLVERR=1 and the value does not change |5.1, 8.3, D4 |Read 0x008, write 32'hFFFF_FFFF to 0x008, expect PSLVERR=1, read back, expect the same value as before. (STATUS is 0 in this run; a stronger "value unchanged" check with non-zero inputs waits for the M3-side driver) | m1_status_write_test | PASS |
| D2 |Writing any RES_* or ERR_FLAG gives PSLVERR=1 and the value does not change |5.1, 8.3, D4 |For 0x018, 0x01C, 0x020, 0x024, 0x028: read, write 32'hFFFF_FFFF, expect PSLVERR=1, read back the unchanged value. (All five are 0 in this run; a stronger check with non-zero inputs waits for the M3-side driver) | m1_result_err_write_test | PASS |
| D3 | | | | | TODO |
| D4 | | | | | TODO |
| D5 | | | | | TODO |
| D6 | | | | | TODO |

## E. Interrupts and RW1C IRQ_STA (spec 5.1, 8.2, D6, D15)

| ID | Feature | Spec | How checked | Test | Status |
|---|---|---|---|---|---|
| E1 | | | | | TODO |
| E2 | | | | | TODO |
| E3 | | | | | TODO |
| E4 | | | | | TODO |
| E5 | | | | | TODO |
| E6 | | | | | TODO |
| E7 | | | | | TODO |
| E8 | | | | | TODO |
| E9 | | | | | TODO |
| E10 | | | | | TODO |
| E11 | | | | | TODO |
| E12 | | | | | TODO |
| E13 | | | | | TODO |

## F. Address map and PSLVERR (spec 4.2, 8.3, D3, D13)

Rows in this section were written with AI assistance.

| ID | Feature | Spec | How checked | Test | Status |
|---|---|---|---|---|---|
| F1 | Reading every defined CSR gives PSLVERR=0 | 4.2, 8.3 | Read the 11 CSRs 0x000-0x028, expect PSLVERR=0 each | m1_csr_read_test | PASS |
| F2 | Writing every writable CSR gives PSLVERR=0 | 8.3, D4 | Write CTRL (32'h0, so no start), CFG, IRQ_EN, IRQ_STA, PKT_LEN_EXP, expect PSLVERR=0 each | m1_csr_write_test | PASS |
| F3 | Reading the reserved range 0x02C-0x03F gives PSLVERR=1 and PRDATA=0 | 4.2, D13 | Read 0x02C, 0x030, 0x034, 0x038, 0x03C | m1_reserved_read_test | PASS |
| F4 | Writing the reserved range gives PSLVERR=1 and no side effect | 4.2, 8.3 | Set CFG=0, write 32'hFFFF_FFFF to each address in the range, then read every CSR: unchanged | m1_reserved_write_test | PASS |
| F5 | Addresses 0x060 and above give PSLVERR=1, PRDATA=0 and no side effect | 4.2, 8.3, D13 | Write a baseline, then write and read 0x060, 0x064, 0x100, 0x104, 0x140, 0x7FC, 0xFFC. Read back all CSRs and PKT_MEM: unchanged | m1_undefined_addr_test | PASS |
| F6 | Misaligned addresses give PSLVERR=1 and no side effect | 4.2, D3 | Write a baseline, then write and read 0x001-0x003, 0x005, 0x00D, 0x015, 0x041, 0x042, 0x05D-0x05F. Read back all: unchanged | m1_misaligned_test | PASS |
| F7 | PSLVERR is 0 in SETUP and when idle, even for a transfer that will fail | D13 | Sample PSLVERR in SETUP and idle cycles around a transfer to a reserved address (needs an assertion) |  | TODO |

## G. PKT_MEM window (spec 6, D2)

Rows in this section were written with AI assistance.

| ID | Feature | Spec | How checked | Test | Status |
|---|---|---|---|---|---|
| G1 | The eight words map to 0x040 + 4N | 6.1 | Write a different value to each word, read each back (pin check on pkt_mem_addr_o / wdata_o pending) | m1_pkt_mem_rw_test | PARTIAL |
| G2 | Write order does not matter | 6.1 | Write the eight words in reverse order, read back in order | m1_pkt_mem_rw_test | PASS |
| G3 | Writing one word does not disturb the others | 6.1 | Rewrite word 3 only, read all eight | m1_pkt_mem_rw_test | PASS |
| G4 | All 32 data bits are stored | 6.2 | All ones, all zeros, A5/5A patterns and a walking one on word 0 | m1_pkt_mem_data_test | PASS |
| G5 | Reading PKT_MEM gives the SRAM content with PSLVERR=0 | 6.3, D2 | Read each word after writing it (pin check that pkt_mem_re_o rises in SETUP pending) | m1_pkt_mem_rw_test | PARTIAL |
| G6 | Writing PKT_MEM while busy_i=1 gives PSLVERR=1 and the SRAM is unchanged | 6.3, 8.3 | Drive busy_i=1, write a word, read back the old value (needs the M3-side driver) |  | TODO |
| G7 | Reading PKT_MEM while busy_i=1 is allowed | 6.3 | Drive busy_i=1, read a word: PSLVERR=0 and the stored value (needs the M3-side driver) |  | TODO |
| G8 | Writes work again after busy_i drops | 6.3 | busy_i 1 then 0, write, read back the new value (needs the M3-side driver) |  | TODO |
| G9 | Back-to-back PKT_MEM reads return the right data | D2 | Eight reads with no idle cycle between them (the APB driver always inserts one today) |  | TODO |
| G10 | CSR accesses never change the SRAM | 6.3 | Fill PKT_MEM, write and read every CSR, read PKT_MEM back (pin check on pkt_mem_we_o pending) | m1_pkt_mem_isolation_test | PARTIAL |

## H. APB protocol behaviour (spec 4.1)

| ID | Feature | Spec | How checked | Test | Status |
|---|---|---|---|---|---|
| H1 | | | | | TODO |
| H2 | | | | | TODO |
| H3 | | | | | TODO |
| H4 | | | | | TODO |
| H5 | | | | | TODO |
| H6 | | | | | TODO |

## I. Rows that fit nowhere above

| ID | Feature | Spec | How checked | Test | Status |
|---|---|---|---|---|---|
| I1 | | | | | TODO |
| I2 | | | | | TODO |

## J. For later (not testable on M1 alone)

| ID | What the spec says | Why not M1 | Test it in |
|---|---|---|---|
| J1 | algo_mode=0 skips hdr_chk and forces chk_error=0 | M3 does the check | Lab2, M3 plan |
| J2 | type_mask blocks pkt_type values; mask 0000 rejects every type | M3 does the check | Lab2, M3 plan |
| J3 | After an accepted start, STATUS.busy becomes 1 | busy comes from M3 | Lab3, integration |

## Suggested order for writing the tests

1. The APB `apb_write` / `apb_read` tasks (they return PSLVERR too).
2. Section A, then B, then D (simple register checks).
3. Section F and G (addresses and memory, needs M2 in the bench).
4. Section C and E (start pulse and interrupts: they need cycle-level checks).
5. Section H last (protocol timing, a good place to add SVA assertions).

Add one `check_eq` per expected value, with a name that includes the row ID, for example `check_eq("B4 exp_pkt_len", got, 32'h3F)`.
