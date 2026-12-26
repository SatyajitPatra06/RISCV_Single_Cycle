// Minimal environment for the official rv32ui tests. This core has no CSRs or
// traps, so the result is reported with a plain store instead of an ECALL.
#pragma once
#define RVTEST_RV32U
#define RVTEST_RV64U
#define TESTNUM gp
#define RVTEST_CODE_BEGIN .section .text.init; .globl _start; _start: li gp, 0;
#define RVTEST_CODE_END
#define RVTEST_PASS li t6, 0x3000; li t5, 1; sw t5, 0(t6); 1: j 1b;
#define RVTEST_FAIL sll gp, gp, 1; or gp, gp, 1; li t6, 0x3000; sw gp, 0(t6); 1: j 1b;
#define EXTRA_DATA
#define RVTEST_DATA_BEGIN
#define RVTEST_DATA_END
