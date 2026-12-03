	.arch armv8-a
	.file	"fgemm.c"
	.text
	.align	2
	.global	fgemm
	.type	fgemm, %function

// personal note: pointers are 64 bit so they use x registers
// input argumnets that are integers use the w registers
//  note: LDR Ra, [Rb] loads value of the address at Rb into Ra
// 		  STR Ra, [RB] stores the value in Ra and puts it at address Rb
fgemm:
.LFB0:
	.cfi_startproc
	sub	sp, sp, #64
	.cfi_def_cfa_offset 64 		// shadow copying
	str	w0, [sp, 44] 			// int m
	str	w1, [sp, 40] 			// int n
	str	w2, [sp, 36] 			// int k
	str	x3, [sp, 24] 			// float *A
	str	x4, [sp, 16] 			// float *B
	str	x5, [sp, 8] 			// float *C
	str	wzr, [sp, 48] 			// int i = 0
	b	.L2
.L7:
	str	wzr, [sp, 52] 			// int j = 0
	b	.L3
.L6:
	str	wzr, [sp, 56] 			// float sum = 0.0
	str	wzr, [sp, 60] 			// int p = 0

	// NEW CODE
	// calculate pointer for A
	ldr x0, [sp, 24] 			// x0 = *A
	ldr w1, [sp, 48] 			// w1 = i
	ldr w2, [sp, 36] 			// w2 = k
	mul w1, w1, w2 				// w1 = i*k
	sxtw x1, w1 				// extend index
	lsl x1, x1, #2 				// multiply by 4 bytes
	add x9, x0, x1 				// x9 = *A[i*k]

	// calculate pointer for B
	ldr x0, [sp, 16] 			// x0 = *B
	ldr w1, [sp, 60] 			// w1 = p
	ldr w2, [sp, 40] 			// w2 = n
	mul w1, w1, w2 				// w1 = p*n
	sxtw x1, w1 				// extend index
	lsl x1, x1, #2 				// multiply by 4 bytes
	add x10, x0, x1 			// x10 = *B[p*n]
	b	.L4


// start of the loop
.L5:
	// s1 = A[i * k + p]
	// also the same as *(A + (i*k+p))
	//ldr	w1, [sp, 48] 			// w1 = i
	//ldr	w0, [sp, 36] 			// w0 = k
	//mul	w1, w1, w0 				// w1 = i * k
	//ldr	w0, [sp, 60] 			// w0 = p
	//add	w0, w1, w0 				// w0 = (i*k) + p
	//sxtw	x0, w0 				// sign extend index to 64 bits
	//lsl	x0, x0, 2 				// multiply index by 4 beacuse float=4
	//ldr	x1, [sp, 24] 			// x1 = *A
	//add	x0, x1, x0 				// calculate address of A[i*k+p]
	//ldr	s1, [x0] 				// load A[i*k+p]
	ldr	s1, [x9], #4


	// s0 = B[p*n+j]
	//ldr	w1, [sp, 60] 			// w1 = p
	//ldr	w0, [sp, 40] 			// w0 = int n
	//mul	w1, w1, w0 				// w1 = p * n
	//ldr	w0, [sp, 52] 			// w0 = int j
	//add	w0, w1, w0 				// w0 = p*n + j
	//sxtw	x0, w0 				// x0 = sign ext w0 (index)
	//lsl	x0, x0, 2 				// index * 4
	//ldr	x1, [sp, 16] 			// x1 = *B
	//add	x0, x1, x0 				// x0 = *B + index (calc address)
	//ldr	s0, [x0] 				// s0 = B[p*n+j]
	ldr	s0, [x10], #16

	// sum = contents at A[i*k+p] * contents of B[p*n+j]
	fmul	s0, s1, s0 			// s0 = A[i*k+p] * B[p*n+j]

	
	ldr	s1, [sp, 56] 			// load value of sum
	fadd	s0, s1, s0 			// sum += s0
	str	s0, [sp, 56] 			// store back into sum
	ldr	w0, [sp, 60]
	add	w0, w0, 1
	str	w0, [sp, 60]
.L4:
	ldr	w1, [sp, 60]
	ldr	w0, [sp, 36]
	cmp	w1, w0
	blt	.L5
	ldr	w1, [sp, 48]
	ldr	w0, [sp, 40]
	mul	w1, w1, w0
	ldr	w0, [sp, 52]
	add	w0, w1, w0
	sxtw	x0, w0
	lsl	x0, x0, 2
	ldr	x1, [sp, 8]
	add	x0, x1, x0
	ldr	s0, [sp, 56]
	str	s0, [x0]
	ldr	w0, [sp, 52]
	add	w0, w0, 1
	str	w0, [sp, 52]
.L3:
	ldr	w1, [sp, 52]
	ldr	w0, [sp, 40]
	cmp	w1, w0
	blt	.L6
	ldr	w0, [sp, 48]
	add	w0, w0, 1
	str	w0, [sp, 48]
.L2:
	ldr	w1, [sp, 48]
	ldr	w0, [sp, 44]
	cmp	w1, w0
	blt	.L7
	nop
	nop
	add	sp, sp, 64
	.cfi_def_cfa_offset 0
	ret
	.cfi_endproc
.LFE0:
	.size	fgemm, .-fgemm
	.ident	"GCC: (Ubuntu 9.4.0-1ubuntu1~20.04.2) 9.4.0"
	.section	.note.GNU-stack,"",@progbits
