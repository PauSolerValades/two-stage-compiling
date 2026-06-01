# Two-Stage Compilation Proof of Concept

This is a proof of concept to apply to the [des-ctic-dev](https://github.com/PauSolerValades/des-ctic-dev) repository.

**Objective** Allow compiler optimization only possible with compile time information providing it in runtime.

Imagine a program that changes it's behaviour according to some runtime options or logic, such as runtime dynamic dispatch, or logic branching according to one or several options. This program has ---broadly--- two parts:
1. Parsing the runtime variables or configuration.
2. The functionality or logic of the problem.

The idea that this repository showcases is the use of two programs according to partition above of the two programs:
1. Parses the runtime information, validates it and formats it. Then, invoques the Zig compiler to compile the logic of the program with the runtime information as compile time information.
2. The compiler now will be able to use the runtime informaiton as information to optimize, that is: remove unused bogic branches, VTable dereferences or switch simplification.

As the use of the whole program now requires two compilations, I'll call this idea a two-stage compilation!

## Set-up 

This already described recipe is showcased with a compute the nth Fibonacci number and writes them all into the file. the `src/main-unique.zig` is the normal program,

## Results 


## Pros and Cons
