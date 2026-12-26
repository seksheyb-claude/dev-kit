---
name: cpp-pro
description: Use when building, debugging or optimising C++ — CMake builds, templates and concepts, coroutines, concurrency, SIMD, memory errors.
license: MIT
---

# C++ Pro

The outcome is code that builds at the project's C++ standard with its compilers, and runs its tests clean under AddressSanitizer and UndefinedBehaviorSanitizer (ThreadSanitizer, in a separate build, for concurrent code).

Read the standard and toolchain from the build files and CI. Do not raise either in passing.

## Version facts

- GCC 16 compiles `-std=gnu++20` by default; earlier releases defaulted to `gnu++17`. Set the standard in the build (`CMAKE_CXX_STANDARD`) so it does not move with the compiler.
- C++26's technical content was finished in March 2026: reflection, contracts, `std::execution` and a hardened standard library. Compiler support is partial, so check each feature on the project's compiler before using it. GCC 16 needs `-std=c++26 -freflection` for reflection.
- CMake 4.0 removed compatibility with policy versions below 3.5: an old `cmake_minimum_required`, often in a vendored dependency, is now an error.
