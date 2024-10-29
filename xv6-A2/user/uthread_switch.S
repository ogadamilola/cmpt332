	.text

	/*
         * save the old thread's registers,
         * restore the new thread's registers.
         */

	.globl thread_switch
thread_switch:
	/* YOUR CODE HERE */
     /* CMPT 332 GROUP 70 Change, Fall 2024 */
    sd ra, 0(a0)          # Save return address of current thread
    sd sp, 8(a0)          # Save stack pointer of current thread

    # Save callee-saved registers
    sd s0, 16(a0)
    sd s1, 24(a0)
    sd s2, 32(a0)

    # Restore the next thread’s saved registers
    ld ra, 0(a1)          # Load return address for next thread
    ld sp, 8(a1)          # Load stack pointer for next thread

    # Restore callee-saved registers
    ld s0, 16(a1)
    ld s1, 24(a1)
    ld s2, 32(a1)
	ret    /* return to ra */
