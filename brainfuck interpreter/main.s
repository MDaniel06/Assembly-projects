.global main

# Reconstructed from build/main.o (the original main.s was missing).

usage_format: .asciz "usage: %s <filename>\n"

# int main(int argc, char ** argv)
#
# Reads the file given as the first command line argument
# and passes its contents to the brainfuck subroutine.
main:
	pushq %rbp
	movq %rsp, %rbp

	# internal stack usage:
	#  -8(%rbp) number of bytes read (filled in by read_file)
	# -16(%rbp) address of the buffer holding the file contents
	subq $16, %rsp

	# We need exactly one argument (argc == 2).
	cmpq $2, %rdi
	jne wrong_argc

	# read_file(argv[1], &read_bytes)
	movq 8(%rsi), %rdi
	leaq -8(%rbp), %rsi
	call read_file
	testq %rax, %rax
	jz failed
	movq %rax, -16(%rbp)

	# brainfuck(file_contents)
	movq %rax, %rdi
	call brainfuck

	# free(file_contents)
	movq -16(%rbp), %rdi
	call free

	# return 0
	movq $0, %rax
	movq %rbp, %rsp
	popq %rbp
	ret

wrong_argc:
	# printf(usage_format, argv[0])
	movq $usage_format, %rdi
	movq (%rsi), %rsi
	call printf

failed:
	# return 1
	movq $1, %rax
	movq %rbp, %rsp
	popq %rbp
	ret
