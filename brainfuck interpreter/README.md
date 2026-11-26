# Brainfuck Interpreter in x86-64 Assembly

A [Brainfuck](https://en.wikipedia.org/wiki/Brainfuck) interpreter written in
x86-64 assembly (AT&T syntax) for Linux. It reads a `.b` source file and
executes it directly, using the C standard library only for I/O
(`putchar`, `getchar`, `fopen`, ...).

## Requirements

- Linux on x86-64 (WSL works too)
- `gcc` (used as assembler and linker)
- `make`

On Ubuntu / Debian:

```bash
sudo apt install build-essential
```

## Build

```bash
make
```

This assembles every `.s` file into `build/` and links the `brainfuck`
executable. To remove all build output:

```bash
make clean
```

## Usage

```bash
./brainfuck <file.b>
```

Example: create a Hello World program and run it:

```bash
printf '++++++++[>++++[>++>+++>+++>+<<<<-]>+>+>->>+[<]<-]>>.>---.+++++++..+++.>>.<-.<.+++.------.--------.>>+.>++.' > hello_world.b
./brainfuck hello_world.b
```

Output:

```
Hello World!
```

Programs that read input (`,`) take it from standard input:

```bash
printf ',.,.,.' > echo3.b
echo "abc" | ./brainfuck echo3.b      # prints: abc
```

Running without an argument prints a usage message and exits with code `1`.

## Supported commands

| Command | Meaning                                                        |
|---------|----------------------------------------------------------------|
| `>`     | Move the data pointer one cell to the right                    |
| `<`     | Move the data pointer one cell to the left                     |
| `+`     | Increment the current cell (wraps 255 → 0)                     |
| `-`     | Decrement the current cell (wraps 0 → 255)                     |
| `.`     | Print the current cell as an ASCII character                   |
| `,`     | Read one character from standard input into the current cell   |
| `[`     | If the current cell is 0, jump past the matching `]`           |
| `]`     | If the current cell is not 0, jump back to the matching `[`    |

Any other character is ignored, so programs can contain comments.

## How it works

The memory tape is an array of **30 000 one-byte cells** in `.bss`,
all initialised to 0.

The interpreter keeps its state in callee-saved registers, so the values
survive the calls to `putchar` / `getchar`:

| Register | Role                                                   |
|----------|--------------------------------------------------------|
| `%r12`   | Instruction pointer: current character in the source  |
| `%rbx`   | Data pointer: current cell on the tape                 |

The main loop reads one character at a time and dispatches on it.
The source string is null-terminated, so a `0` byte ends execution.

Loops are handled by scanning the source at runtime. When a jump is needed,
the interpreter walks forward (for `[`) or backward (for `]`) and keeps
a bracket counter in `%rcx`. Every bracket of the same kind increments the
counter and every matching bracket decrements it. The jump target is
reached when the counter hits 0, which handles nested loops correctly.

## Project structure

| File          | Description                                                        |
|---------------|--------------------------------------------------------------------|
| `brainfuck.s` | The interpreter: the `brainfuck(char *code)` subroutine            |
| `main.s`      | Entry point: checks the arguments, reads the file, calls `brainfuck` |
| `read_file.s` | Helper subroutine that loads a whole file into a heap buffer       |
| `Makefile`    | Build rules                                                        |
| `hello.b`     | Sample Brainfuck program                                           |

## Limitations

- **No bounds checking:** moving left of cell 0 or right of cell 29 999
  reads and writes memory outside the tape.
- **Unmatched brackets** are not detected. A `[` or `]` without a pair
  makes the interpreter scan past the end or start of the program.
- **End of input:** when `,` reaches end of input, `getchar` returns `EOF`
  and the cell is set to `255`. Programs that expect `0` on EOF
  (for example `,[.,]`) will loop forever.
