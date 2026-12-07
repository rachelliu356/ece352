; Vector Test Program 1
;
; Loads two vectors from memory with VLOAD, adds them with VADD, and stores
; the result with VSTORE. Then it reads one element back with a scalar LOAD
; and runs a loop that accumulates a vector (v2 += v0 three times) to check
; that VADD works together with the branch logic.
;
; ASSUMPTIONS (adjust if your processor differs):
;   - a vector is 4 consecutive bytes in memory (element 0 at the lowest address)
;   - vload/vstore take their address from a k register, like load/store
;   - ori ORs its immediate into k1, so k1 must be cleared first
;
; Memory map (data placed at 64+ so addresses are reachable via ori + shiftl):
;   64: A  = 1, 2, 3, 4
;   68: B  = 10, 20, 30, 40
;   72: R1 = A+B result      -> 11, 22, 33, 44
;   76: R2 = accumulator     -> 33, 66, 99, 132 (0x84)
;
; Final result should be:
; k0: 00   k1: 4C    k2: 21    k3: 0B
; v0: 0B 16 21 2C    v1: 0A 14 1E 28    v2: 21 42 63 84
;
	sub	k1,k1		; clear k1
	ori	16		; k1 = 16
	shiftl	k1,2		; k1 = 64 (address of A)
	vload	v0,(k1)		; v0 = 1,2,3,4
	ori	4		; k1 = 68 (address of B)
	vload	v1,(k1)		; v1 = 10,20,30,40
	vadd	v0,v1		; v0 = 11,22,33,44
	sub	k1,k1		; clear k1
	ori	18		; k1 = 18
	shiftl	k1,2		; k1 = 72 (address of R1)
	vstore	v0,(k1)		; mem[72..75] = 11,22,33,44
	load	k3,(k1)		; k3 = 11 (0x0B), checks vstore element 0
	ori	4		; k1 = 76 (address of R2, all zeros)
	vload	v2,(k1)		; v2 = 0,0,0,0
	sub	k0,k0		; clear k0
	sub	k1,k1		; clear k1
	ori	3		; k1 = 3
	add	k0,k1		; k0 = 3 (loop counter)
	sub	k1,k1		; clear k1
	ori	1		; k1 = 1 (decrement value)
loop	vadd	v2,v0		; v2 += v0
	sub	k0,k1		; decrement counter
	bnz	loop		; repeat until k0 = 0 (v2 = 3 * v0)
	sub	k1,k1		; clear k1
	ori	19		; k1 = 19
	shiftl	k1,2		; k1 = 76
	vstore	v2,(k1)		; mem[76..79] = 33,66,99,132
	load	k2,(k1)		; k2 = 33 (0x21)
	nop
	nop
	stop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	org	64
vecA	db	1
	db	2
	db	3
	db	4
vecB	db	10
	db	20
	db	30
	db	40
res1	db	0
	db	0
	db	0
	db	0
res2	db	0
	db	0
	db	0
	db	0