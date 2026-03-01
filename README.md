# Belle2_Assignment — Multi-Architecture Prefix Python Build System

A GNU Make–based build system that compiles a fully prefix-isolated Python 3.12 stack from source, supporting both:

* Native x86-64 builds
* Cross-compiled ARM64 (aarch64) builds

All artifacts are installed under an architecture-scoped prefix and do not touch system libraries.

---

## Core Design Goals

* Deterministic builds
* No system library leakage
* Clean cross-compile separation
* Per-architecture isolation
* Minimal host contamination
* Reproducible dependency graph

---

## Features

### 1. Fully Isolated Prefix

All components install under:

```
prefix/<arch>/
```

Examples:

```
prefix/native/
prefix/arm64/
```

Key properties:

* No writes to `/usr`
* No system library linking
* `RPATH` baked into binaries:

  ```
  -Wl,-rpath,$(PREFIX)/lib
  ```

This ensures the stack is self-contained and relocatable within the prefix.

---

### 2. Dual Architecture Support

| Mode            | Compiler                  | Notes         |
| --------------- | ------------------------- | ------------- |
| `ARCH=native` | `gcc`                   | Host build    |
| `ARCH=arm64`  | `aarch64-linux-gnu-gcc` | Cross compile |

Cross-compiling Python requires a previously built native Python. That native interpreter is passed via:

```
--with-build-python=<prefix/native/bin/python3>
```

This is required because Python’s build system executes helper programs during the build.

---

### 3. Dependency Stack

Build order is enforced explicitly in the Makefile:

| Package      | Version |
| ------------ | ------- |
| zlib         | 1.3.2   |
| libffi       | 3.4.4   |
| SQLite       | 3510200 |
| xz (liblzma) | 5.8.2   |
| Python       | 3.12.12 |

Python depends on all four libraries listed above (zlib (needed for cross-compilation), libffi, SQLite, and xz).

Each package is built:

* Out-of-tree
* Installed into `prefix/<arch>`
* Logged under `logs/<arch>/`

---

### 4. Clean Python Configure Environment

Python’s `configure` runs under:

```
env -i
```

This strips the host environment entirely.

Only the following are injected:

* `PATH`
* `CC`, `CXX`
* `CPPFLAGS`
* `LDFLAGS`
* `CONFIG_SITE`
* `PKG_CONFIG=false` (cross builds)

This prevents accidental detection of system libraries.

---

### 5. Autoconf Cross Overrides (`config.site`)

Cross-compilation cannot execute probe binaries.

`config.site` pre-sets autoconf cache variables such as:

```
ac_cv_file__dev_ptmx=yes
ac_cv_file__dev_ptc=no
ac_cv_lib_nsl_yp_get_default_domain=no
ac_cv_lib_tirpc_clnt_create=no
```

This prevents invalid runtime checks during cross builds.

config.site is injected only during the Python configure step via CONFIG_SITE. Other packages (zlib, libffi, SQLite, xz) do not use it.

---

### 6. pkg-config Suppression (ARM)

For cross builds:

```
PKG_CONFIG=false
```

This prevents pkg-config from re-enabling system libraries (e.g. libnsl / tirpc) during detection.

---

### 7. Parallel Builds

```
JOBS ?= $(shell nproc)
```

Override with:

```
make JOBS=8
```

---

### 8. Per-Architecture Logging

All build logs go to:

```
logs/<arch>/<package>.log
```

On failure, the failing log path is printed.

---

## Directory Layout

```
assign_stack/
├── Makefile
├── config.mk
├── toolchain.mk
├── versions.mk
├── config.site
├── packages/
│   ├── zlib.mk
│   ├── libffi.mk
│   ├── sqlite.mk
│   ├── xz.mk
│   └── python.mk
├── sources/
├── build/<arch>/
├── prefix/<arch>/
└── logs/<arch>/
```

---

## Prerequisites

Debian / Ubuntu:

```bash
sudo apt install build-essential wget pkg-config \
    gcc-aarch64-linux-gnu g++-aarch64-linux-gnu \
    binutils-aarch64-linux-gnu
```

Only the cross compilers are required for ARM64 builds.

**NOTE:** - binutils-aarch64-linux-gnu is required for ARM64 verification (readelf) during make test-arm.

---

## Usage

### Enter the Project Directory

```bash
cd assign_stack
```

All commands below assume you are inside the assign_stack/ root directory.

### Native Build

```bash
make
```

Equivalent to:

```bash
make ARCH=native
```

Builds full stack and runs native tests.

---

### ARM64 Cross Build

Step 1 — Build native Python (required):

```bash
make ARCH=native
```

Step 2 — Cross compile:

```bash
make ARCH=arm64
```

---

## Targets

Build components individually:

```bash
make zlib
make libffi
make sqlite
make xz
make python
```

Testing:

```bash
make test
make test-native
make test-arm
```

Cleaning:

```bash
make clean        # removes build/<arch>
make distclean    # removes build/, prefix/, logs/
```

Override example:

```bash
make ARCH=arm64 JOBS=8
```

---

## Post-Build Verification

### Native

* Imports:
  * `sqlite3`
  * `ctypes`
  * `lzma`
* Uses `ldd` to verify dynamic modules link to `prefix/native`

### ARM64

* Confirms ELF header:

```
   ARM aarch64
```

* Verifies the ELF dynamic section (RUNPATH/RPATH) contains `prefix/arm64`

> **NOTE:** ARM64 verification is static only (using `readelf` and dynamic section inspection).
> No ARM binaries are executed on the x86 host. This requires the cross binutils package
> (`aarch64-linux-gnu-readelf`).

* If verification fails, inspect the corresponding build log under:

```
   logs/<arch>/
```

---

## Using the Installed Stack

After a successful build, downstream software can use the prefix-installed toolchain by
exporting the appropriate environment variables.

### Native

```bash
export PATH=$(pwd)/prefix/native/bin:$PATH
export LD_LIBRARY_PATH=$(pwd)/prefix/native/lib:$LD_LIBRARY_PATH
```

### ARM64 (on an ARM system)

```bash
export PATH=$(pwd)/prefix/arm64/bin:$PATH
export LD_LIBRARY_PATH=$(pwd)/prefix/arm64/lib:$LD_LIBRARY_PATH
```

This ensures:

* The correct Python interpreter from the prefix is used
* Prefix-installed libraries are resolved before system libraries
* System site-packages are not implicitly used
* Downstream software links against the isolated stack

> Because RUNPATH is embedded in the Python binary, `LD_LIBRARY_PATH` is not strictly required at runtime. It is included here to guarantee deterministic behavior for downstream builds that may not inherit embedded runpaths.

---

## Key Python Build Flags

| Flag                         | Purpose                                |
| ---------------------------- | -------------------------------------- |
| `env -i`                   | Removes host environment contamination |
| `--prefix=$(PREFIX)`       | Isolated install location              |
| `-Wl,-rpath,$(PREFIX)/lib` | Prefix-based dynamic linking           |
| `--build / --host`         | Cross triplet specification            |
| `--with-build-python`      | Native interpreter for cross builds    |
| `--without-ensurepip`      | Skip pip bootstrap                     |
| `--disable-ipv6`           | Reduce cross probe surface             |
| `PKG_CONFIG=false`         | Prevent system pkg-config interference |

For native builds (ARCH=native), --build and --host are omitted entirely. These flags are injected only when ARCH=arm64 to enable cross-compilation.

---

## What This Project Demonstrates

* Proper cross-compilation handling for Autoconf projects
* Deterministic dependency isolation
* Clean prefix-based toolchain design
* Correct separation of build vs host logic
* Architecture-aware validation strategy

## AI Assistance Disclaimer

Portions of this project were developed with the assistance of AI-based tools. AI was used primarily for guidance on build system design, cross-compilation debugging, and documentation refinement.

All architectural decisions, implementation logic, debugging validation, and final code integration were performed and verified manually.

The author takes full responsibility for the correctness, functionality, and design of this build system.
