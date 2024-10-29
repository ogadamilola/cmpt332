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

        /* Load the next thread's registers */
        ld ra, 0(a1)        /* Load return address */
        ld sp, 8(a1)        /* Load stack pointer */
	ret    /* return to ra */
