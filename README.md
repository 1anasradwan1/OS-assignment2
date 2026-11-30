# OS-assignment2

# OS Lab 5: Process Management, Linker and Loader

Basic `fork()` and C-style development exercises for **CSE233 – Operating Systems** (Alamein International University). The project shows how processes are created and controlled on Linux, and what the linker and loader do when a C program is built and run.

## Table of Contents

- [Background](#background)
- [Install](#install)
- [Usage](#usage)
- [What Each Example Does](#what-each-example-does)
- [The Job of the Linker](#the-job-of-the-linker)
- [The Job of the Loader](#the-job-of-the-loader)
- [Project Structure](#project-structure)
- [License](#license)

## Background

The lab covers three topics:

1. **Process creation**: using the `fork()` system call from C.
2. **Process control**: starting, listing, pausing, resuming and killing processes from the shell.
3. **Linker and loader**: building a program from several source files, and inspecting the shared libraries it needs at run time.

## Install

You need a Linux system (or WSL) with GCC and `make`:

```bash
sudo apt install gcc make
```

Clone the repository:

```bash
git clone https://github.com/<your-username>/os-lab5-process-management.git
cd os-lab5-process-management
```

## Usage

| Command | What it does |
|---|---|
| `make` | Compiles all three C programs |
| `make run` | Builds and runs every example |
| `make run-fork` | Exercise 1: `fork()` |
| `make run-linker` | Exercise 5: linking two files |
| `make run-loader` | Exercise 6: `ldd` and the simple program |
| `make run-process-control` | Exercises 2–4: background, pause, resume, kill |
| `make clean` | Deletes compiled binaries |

### Example output

```
$ make run-fork
This is the parent process. PID: 265
This is the child process. PID: 266

$ make run-linker
Hello from file1!

$ make run-loader
linux-vdso.so.1 (0x00007faad6a38000)
libc.so.6 => /lib/x86_64-linux-gnu/libc.so.6 (0x00007faad6800000)
/lib64/ld-linux-x86-64.so.2 (0x00007faad6a3a000)
This is a simple program.
```

PIDs and memory addresses will differ on your machine.

## What Each Example Does

### Exercise 1: `process_creation.c` (`fork()`)

`fork()` creates a new process by duplicating the calling one. After the call, two processes run the same code, and the return value tells them apart:

- `pid == 0`: this is the **child** process, which prints its own PID with `getpid()`.
- `pid > 0`: this is the **parent** process; `pid` holds the child's PID.
- `pid < 0`: `fork()` **failed** (for example, out of resources).

Both processes print one line, so you see two messages. The order can vary because the OS scheduler decides which process runs first.

### Exercises 2–4: `process_control.sh` (start, pause, resume, stop)

| Step | Command | Explanation |
|---|---|---|
| Start in background | `sleep 300 &` | The `&` runs the command in the background so the shell stays usable. |
| List jobs | `jobs` | Shows background jobs started from this shell. |
| Find the PID | `ps aux \| grep sleep` | Lists processes and filters for `sleep`. |
| Pause | `kill -STOP <PID>` | Sends `SIGSTOP`; the process is suspended (state `T`). It cannot be caught or ignored. |
| Resume | `kill -CONT <PID>` | Sends `SIGCONT`; the process continues. |
| Stop | `kill <PID>` | Sends `SIGTERM`, asking the process to terminate. |
| Verify | `ps aux \| grep sleep` | The process no longer appears. |

Despite its name, `kill` just sends a signal; which signal decides what happens.

### Exercise 5: `file1.c` + `file2.c` (linking)

- `file1.c` **defines** `hello()`, which prints a message.
- `file2.c` **declares** `void hello();` and calls it from `main()`, but does not define it.

Each file compiles on its own into an object file. `file2.c` leaves a placeholder for `hello`, and the linker fills it in with the address from `file1.c`:

```bash
gcc file1.c file2.c -o output_program
```

**Experiment:** compiling `file2.c` alone (`gcc file2.c -o test`) fails with `undefined reference to 'hello'`. This is a *linker* error, not a compiler error. Changing the message in `file1.c` and rebuilding changes the output without touching `file2.c`.

### Exercise 6: `simple_program.c` (loader and `ldd`)

A minimal program that prints one line with `printf`. `ldd simple_program` lists the shared libraries the loader must bring in:

- `linux-vdso.so.1`: a small library the kernel maps into every process for fast system calls.
- `libc.so.6`: the C standard library, which provides `printf`.
- `ld-linux-x86-64.so.2`: the dynamic loader/linker itself.

## The Job of the Linker

Source code is first translated by the compiler into **object files** (`.o`). Each object file contains machine code, but references to functions and variables defined elsewhere are left unresolved. The **linker** combines everything into one executable:

1. **Symbol resolution**: matches each reference (like the call to `hello()`) to exactly one definition. If none is found, you get `undefined reference`; if two are found, `multiple definition`.
2. **Relocation**: assigns final addresses to code and data and patches the references to use them.
3. **Combining**: merges the code and data sections from all object files and libraries into a single executable file.

The linker works at **build time**. Static linking copies library code into the executable; dynamic linking only records which shared libraries will be needed later.

## The Job of the Loader

The **loader** is the part of the OS that prepares an executable to run, at **run time**. When you type `./simple_program`:

1. It reads the executable's headers and **loads** the program's code and data into memory.
2. It sets up the **stack** and **heap** and passes in arguments and environment variables.
3. It finds and **maps the shared libraries** (like `libc.so.6`) that the executable depends on, resolving their symbols (done by the dynamic linker `ld-linux`).
4. It jumps to the program's **entry point** so execution begins.

The pipeline is: source code → translator (compiler) → object code → **linker** → executable file → **loader** → memory.

## Project Structure

```
.
├── LICENSE               MIT license
├── Makefile              Builds and runs all examples
├── README.md
├── file1.c               Defines hello()
├── file2.c               Calls hello() (linking demo)
├── process_control.sh    Background / pause / resume / kill demo
├── process_creation.c    fork() demo
└── simple_program.c      Program inspected with ldd
```

## License

Released under the [MIT License](LICENSE).
