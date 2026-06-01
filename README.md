# Two-Stage Compilation Proof of Concept

This is a proof of concept to apply to the [des-ctic-dev](https://github.com/PauSolerValades/des-ctic-dev) repository.

**Objective** Allow compiler optimization only possible with compile time information providing it in runtime.

Imagine a program that changes it's behaviour according to some runtime options or logic, such as runtime dynamic dispatch, or logic branching according to one or several options. This program has ---broadly--- two parts:
1. Parsing the runtime variables or configuration.
2. The functionality or logic of the problem.

The idea that this repository showcases is the use of two programs according to partition above of the two programs:
1. Parses the runtime information, validates it and formats it. Then, invoques the Zig compiler to compile the logic of the program with the runtime information as compile time information.
2. The compiler now will be able to use the runtime information as information to optimize, that is: remove unused bogic branches, VTable dereferences or switch simplification.

As the use of the whole program now requires two compilations, I'll call this idea a two-stage compilation! (probably i did not invent anything new, but did not saw this with zig)

## Set-up 

This already described recipe is showcased with a compute the nth Fibonacci number and writes them all into the file. the `src/main-unique.zig` is the normal program, with the runtime information being a `json` config like this:

```json
{
  "write_to_file": true
}
```

Which will write the output to a file called `fib.txt`, where all the Fibonacci numbers 1-n will be written, one per line.


## Methodology

This repository contains two Zig projects. The `build.zig` on the base of the root compiles the file `src/entrypoint.zig` which parses the runtime information. The `fibonacci/build.zig` compiles the `fibonacci/src` two files.

### Fibonacci

This project contains the logic of the program. This project is very simple, as it's the exact same as `src/main-unique.zig` but with the `fibonacci/build.zig` parsing the configuration path at compile time, with flag `-Dconfig`. As is, this project is runnable by itself with

```bash
zig build run -Dconfig=../true.json -- 10 0 1
```

In general, _if a dynamic configuration is not needed by your program_ this is the correct solution to provide the configuration. See Context for more details.

### Source

This project contains a normal `build.zig` that compiles the `src/entrypoint.zig`. This project does two things:
1. Parse the command line arguments and checks the file existence.
2. Spawns a subprocess which calls the Zig program with the exact command showed above.

In essence, this program has to just parse the arguments, decide which ones need to be compile time information for the second program and do it accordingly.

## Results 

TODO: how do i check the assembles of this? :< 

the binary size with true and false seems to be different, so that is a good indication.

## But when is this useful?

Well, when the hassle of making the two programs gives you a big performance buf. In other words, if you want to provide your user with maximum optimization and a way to proivde options at runtime. The con is obviously, greater compilation times.


