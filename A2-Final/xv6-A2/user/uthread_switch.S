	.text

	/*
         * save the old thread's registers,
         * restore the new thread's registers.
         */

	.globl thread_switch
thread_switch:
	/* YOUR CODE HERE */
        /* CMPT 332 GROUP 70 Change, Fall 2024 */
        sd ra, 0(a0)        /* Save return address */
        sd sp, 8(a0)        /* Save stack pointer */
        sd s0, 16(a0)       /* Save callee-saved register s0 */
        sd s1, 24(a0)       /* Save callee-saved register s1 */
        sd s2, 32(a0)       /* Save callee-saved register s2 */
        sd s3, 40(a0)       /* ...and so on... */
        sd s4, 48(a0)       
        sd s5, 56(a0)       
        sd s6, 64(a0)       
        sd s7, 72(a0)       
        sd s8, 80(a0)       
        sd s9, 88(a0)       
        sd s10, 96(a0)      
        sd s11, 104(a0)     

        /* Load the next thread's registers */
        ld ra, 0(a1)        /* Load return address */
        ld sp, 8(a1)        /* Load stack pointer */
        ld s0, 16(a1)       /* Load callee-saved register s0 */
        ld s1, 24(a1)       /* Load callee-saved register s1 */
        ld s2, 32(a1)       /* Load callee-saved register s2 */
        ld s3, 40(a1)       /* ...and so on... */
        ld s4, 48(a1)       
        ld s5, 56(a1)       
        ld s6, 64(a1)       
        ld s7, 72(a1)       
        ld s8, 80(a1)      
        ld s9, 88(a1)      
        ld s10, 96(a1)
        ld s11, 104(a1)
	ret    /* return to ra */
